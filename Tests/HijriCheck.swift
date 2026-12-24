import Foundation
@main struct Test {
    static func main() throws {
        let tz = TimeZone(identifier: "Asia/Kolkata")!
        var cal = Calendar(identifier: .gregorian); cal.timeZone = tz
        func date(_ year: Int, _ month: Int, _ day: Int) -> Date { cal.date(from: DateComponents(year: year, month: month, day: day, hour:12))! }
        func r(_ method: HijriMethod, _ offset: Int = 0, _ d: Date? = nil) -> HijriReading {
            HijriReading.make(date: d ?? date(2026,12,23), method: method, correction: offset, timeZone: tz)
        }
        precondition(r(.kashmir).day == 13 && r(.kashmir).month == 7 && r(.kashmir).verifiedReference)
        precondition(r(.pakistan).day == 13 && r(.unitedKingdom).day == 12)
        precondition(r(.kashmir,1).day == 14 && r(.kashmir,1).manual)
        precondition(r(.kashmir,-2).day == 11)
        precondition(r(.kashmir,20).day == 15)
        precondition(!r(.kashmir,0,date(2027,1,9)).verifiedReference)
        precondition(!r(.civil).verifiedReference && !r(.ummAlQura).verifiedReference)
        let path = CommandLine.arguments[1]
        let raw = try Data(contentsOf: URL(fileURLWithPath:path))
        let catalog = try JSONDecoder().decode(AyahCatalog.self, from:raw)
        precondition(catalog.verses.count == 6236 && Set(catalog.verses.compactMap(\.surahNumber)).count == 114)
        precondition(Set(catalog.verses.map(\.id)).count == 6236)
        if ReadingLanguage.publicEnglishOnly {
            precondition(catalog.verses.allSatisfy { !$0.english.isEmpty && $0.urdu.isEmpty })
            precondition(ReadingLanguage.available == [.english, .arabic])
        } else {
            precondition(catalog.verses.allSatisfy { !$0.english.isEmpty && !$0.urdu.isEmpty })
        }
        precondition(catalog.verses.allSatisfy { !$0.arabic.isEmpty })
        precondition(catalog.verses.first?.id == "1:1" && catalog.verses.last?.id == "114:6")
        precondition(QuranLibrary.exactReference("2:2") == "2:2")
        precondition(QuranLibrary.exactReference("02 : 255") == "2:255")
        precondition(QuranLibrary.exactReference("mercy") == nil)
        precondition(QuranLibrary.exactReference("115:1") == nil)
        precondition(HijriHistory.on(month:7,day:13).count == 2)
        precondition(HijriHistory.on(month:7,day:12).isEmpty)
        precondition(HijriHistory.on(month:7,day:27).first?.id == "jerusalem")
        precondition(Set(HijriHistory.events.map(\.id)).count == HijriHistory.events.count)
        precondition(HijriHistory.events.allSatisfy { (1...12).contains($0.month) && (1...30).contains($0.day) && $0.url.scheme == "https" })
        print("PASS: history exact date matching, empty state, references and unique IDs.")
        print("PASS: Kashmir 13 Rajab, UK 12 Rajab; corrections, stale-reference fallback, and full verse JSON decode.")
    }
}
