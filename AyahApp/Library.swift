import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif
private struct CompleteQuran: Decodable { let verses: [Ayah] }
enum QuranLibrary {
    static let verses: [Ayah] = {
        guard let url = Bundle.main.url(forResource: "QuranLibrary", withExtension: "json"), let data = try? Data(contentsOf: url), let catalog = try? JSONDecoder().decode(CompleteQuran.self, from: data) else { return [] }
        return catalog.verses
    }()
    static let chapters = verses.filter { $0.ayahNumber == 1 }
    static func normalize(_ value: String) -> String {
        String(value.unicodeScalars.filter { !CharacterSet.nonBaseCharacters.contains($0) })
            .replacingOccurrences(of: "ٱ", with: "ا").replacingOccurrences(of: "ـ", with: "")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US"))
    }
    static let searchIndex = verses.map { normalize([$0.id, $0.surah, $0.surahArabic ?? "", $0.arabic, $0.english, $0.urdu].joined(separator: " ")) }
    static func exactReference(_ value: String) -> String? {
        let pieces = value.split(separator: ":",omittingEmptySubsequences:false)
        guard pieces.count == 2,
              let surah = Int(pieces[0].trimmingCharacters(in:.whitespaces)),
              let ayah = Int(pieces[1].trimmingCharacters(in:.whitespaces)),
              (1...114).contains(surah), ayah > 0 else { return nil }
        return "\(surah):\(ayah)"
    }
    static func search(_ term: String, chapter: Int) -> [Ayah] {
        let q = normalize(term.trimmingCharacters(in: .whitespacesAndNewlines))
        if q.isEmpty { return verses.filter { chapter == 0 || $0.surahNumber == chapter } }
        if let ref = exactReference(q) {
            return verses.filter { $0.id == ref && (chapter == 0 || $0.surahNumber == chapter) }
        }
        return verses.enumerated().compactMap { i, v in
            (chapter == 0 || v.surahNumber == chapter) && searchIndex[i].contains(q) ? v : nil
        }
    }
}
struct VerseDetail: View {
    let verse: Ayah
    let language: ReadingLanguage
    @Binding var bookmarks: String
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false
    private var saved: Bool { bookmarks.split(separator: ",").contains(Substring(verse.id)) }
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("\(verse.surah) · \(verse.id)").font(.title2.bold())
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.cancelAction)
            }
            Text("\(verse.revelation ?? "Surah") · \(verse.surahAyahs ?? 0) ayahs in surah").font(.subheadline).foregroundStyle(.secondary)
            ScrollView {
                VStack(spacing: 22) {
                    Text(verse.arabic).font(.system(size: 35)).multilineTextAlignment(.center).frame(maxWidth: .infinity).environment(\.layoutDirection, .rightToLeft)
                    if let translation = language.translation(verse) { Text(translation).font(.title3).multilineTextAlignment(.center).frame(maxWidth: .infinity).environment(\.layoutDirection, language == .urdu ? .rightToLeft : .leftToRight) }
                    if language == .urdu, let notes = verse.urduFootnotes, !notes.isEmpty {
                        Divider()
                        Text("Translation notes").font(.headline)
                        Text(notes).font(.callout).frame(maxWidth: .infinity, alignment: .trailing).environment(\.layoutDirection, .rightToLeft)
                    }
                }.padding(24)
            }
            HStack {
                Button { toggleBookmark(verse.id, in: &bookmarks) } label: { Label(saved ? "Remove bookmark" : "Bookmark ayah", systemImage: saved ? "bookmark.fill" : "bookmark") }
                Button {
                    var text = verse.arabic
                    if let translation = language.translation(verse) { text += "\n\n" + translation }
                    if language == .urdu, let notes = verse.urduFootnotes, !notes.isEmpty { text += "\n\n" + notes }
                    text += "\n\nQuran " + verse.id + " · " + verse.surah
                    text += "\nArabic: Tanzil.net"
                    if language.translation(verse) != nil {
                        if language == .english { text += " · " + ReadingLanguage.englishCredit }
                        if language == .urdu { text += " · " + ReadingLanguage.urduCredit }
                    }
                    #if os(macOS)
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(text,forType:.string)
                    #else
                    UIPasteboard.general.string = text
                    #endif
                    copied = true
                } label: { Label(copied ? "Copied" : "Copy ayah",systemImage:copied ? "checkmark" : "doc.on.doc") }
                Spacer()
                if let url = URL(string: "https://quran.com/" + verse.id) { Link("Read in context ↗", destination: url) }
            }
            Text(ReadingLanguage.publicUrduOnly ? "Arabic: Tanzil · Urdu: Muhammad Ibrahim Junagarhi, QuranEnc.com v1.1.3" : "Arabic: Tanzil · English: Pickthall · Urdu: Jalandhry").font(.caption).foregroundStyle(.secondary)
        }.padding(24).frame(minWidth: 480, idealWidth: 590, minHeight: 380, idealHeight: 480)
    }
}
func toggleBookmark(_ id: String, in value: inout String) {
    var list = Set(value.split(separator: ",").map(String.init))
    if list.contains(id) { list.remove(id) } else { list.insert(id) }
    value = list.sorted().joined(separator: ",")
}
struct QuranBrowser: View {
    var language: ReadingLanguage
    @Binding var bookmarks: String
    var bookmarksOnly = false
    @State private var term = ""
    @State private var chapter = 0
    @State private var limit = 100
    @State private var selected: Ayah?
    @AppStorage("lastReadAyah") private var lastRead = ""
    private var saved: Set<String> { Set(bookmarks.split(separator: ",").map(String.init)) }
    var results: [Ayah] {
        let all = QuranLibrary.search(term, chapter: chapter)
        return bookmarksOnly ? all.filter { saved.contains($0.id) } : all
    }
    var body: some View {
        let found = results
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(bookmarksOnly ? "Bookmarks" : "Explore Quran").font(.system(size: 28, weight: .semibold, design: .serif))
                Spacer()
                Text(bookmarksOnly ? "\(saved.count) saved" : "114 surahs · 6,236 ayahs").font(.caption).foregroundStyle(.secondary)
            }
            if !bookmarksOnly {
                if let recent = QuranLibrary.verses.first(where:{ $0.id == lastRead }) {
                    Button { selected = recent } label: { Label("Continue reading · \(recent.surah) \(recent.id)",systemImage:"book.pages") }
                        .buttonStyle(.borderless)
                }
                HStack {
                    Picker("Surah", selection: $chapter) {
                        Text("All surahs").tag(0)
                        ForEach(QuranLibrary.chapters) { v in Text("\(v.surahNumber ?? 0). \(v.surah)").tag(v.surahNumber ?? 0) }
                    }.frame(maxWidth: 240)
                    TextField(ReadingLanguage.publicUrduOnly ? "Search Arabic, Urdu or 2:255" : "Search Arabic, Urdu, English or 2:255", text: $term).textFieldStyle(.roundedBorder)
                }
            }
            if found.isEmpty {
                Spacer()
                ContentUnavailableView(bookmarksOnly ? "No bookmarks yet" : "No matching ayahs", systemImage: bookmarksOnly ? "bookmark" : "magnifyingglass")
                Spacer()
            } else {
                List {
                    ForEach(found.prefix(limit)) { v in
                        HStack(alignment: .top, spacing: 12) {
                            Button { selected = v; lastRead = v.id } label: {
                                VStack(alignment: .leading, spacing: 7) {
                                    Text("\(v.surah) · \(v.id)").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                    Text(v.arabic).font(.system(size: 22)).multilineTextAlignment(.trailing).frame(maxWidth: .infinity, alignment: .trailing).environment(\.layoutDirection, .rightToLeft)
                                    if let translation = language.translation(v) { Text(translation).font(.callout).foregroundStyle(.secondary).lineLimit(2) }
                                }.padding(.vertical, 7)
                            }.buttonStyle(.plain)
                            Button { toggleBookmark(v.id, in: &bookmarks) } label: { Image(systemName: saved.contains(v.id) ? "bookmark.fill" : "bookmark") }.buttonStyle(.borderless).accessibilityLabel(saved.contains(v.id) ? "Remove bookmark" : "Bookmark ayah")
                        }
                    }
                    if found.count > limit { Button("Show more (\(limit) of \(found.count))") { limit += 100 } }
                }.listStyle(.inset)
            }
        }.padding(22)
            .onChange(of: term) { _, _ in limit = 100 }
            .onChange(of: chapter) { _, _ in limit = 100 }
            .sheet(item: $selected) { v in VerseDetail(verse: v, language: language, bookmarks: $bookmarks) }
    }
}

struct HistoricalEvent: Identifiable {
    let id: String
    let month: Int
    let day: Int
    let era: String
    let title: String
    let note: String
    let status: String
    let reference: String
    let url: URL
}
enum HijriHistory {
    // Curated anniversary index, not a complete daily history. Date labels preserve source uncertainty.
    static let events: [HistoricalEvent] = [
        HistoricalEvent(id:"karbala-arrival",month:1,day:2,era:"61 AH",title:"Arrival at Karbala",note:"Husayn ibn Ali and his companions reached Karbala, in present-day Iraq.",status:"Historical account",reference:"Encyclopaedia Iranica · Karbala",url:URL(string:"https://www.iranicaonline.org/articles/karbala/")!),
        HistoricalEvent(id:"ashura-musa",month:1,day:10,era:"Hadith account",title:"Ashura and the deliverance of Musa",note:"The Prophet ﷺ encountered people fasting in Madinah in thanksgiving for the rescue of Musa and his people. He observed the fast.",status:"Hadith",reference:"Sahih al-Bukhari 2004",url:URL(string:"https://sunnah.com/bukhari:2004")!),
        HistoricalEvent(id:"karbala",month:1,day:10,era:"61 AH",title:"The martyrdom of Husayn ibn Ali",note:"Husayn, grandson of the Prophet ﷺ, was killed at Karbala. The event has lasting significance in Muslim history.",status:"Historical account",reference:"Encyclopaedia Iranica · Karbala",url:URL(string:"https://www.iranicaonline.org/articles/karbala/")!),
        HistoricalEvent(id:"ali-birth",month:7,day:13,era:"Before Hijrah",title:"Birth anniversary of Ali ibn Abi Talib",note:"13 Rajab is traditionally observed as Ali’s birth date by many Muslims, particularly in Shia communities. The exact historical day is not independently established.",status:"Traditional date · uncertain",reference:"Imam Ali Holy Shrine · Historical evidence",url:URL(string:"https://en.imamali.net/4318/historical-evidence-concerning-the-birth-of-amir-al-muminin-in-the-kaaba/")!),
        HistoricalEvent(id:"najaf-zarih",month:7,day:13,era:"1361 AH",title:"Unveiling of the Alawi shrine enclosure",note:"A new ornate enclosure at the shrine of Ali in Najaf was unveiled on 13 Rajab 1361 AH, according to the shrine’s account.",status:"Historical account",reference:"Imam Ali Holy Shrine · History of the Alawi Zarih",url:URL(string:"https://en.imamali.net/14551/the-sacred-alawi-zarih-a-narrative-of-history-in-the-frame-of-art/")!),
        HistoricalEvent(id:"jerusalem",month:7,day:27,era:"583 AH",title:"Jerusalem returns to Ayyubid rule",note:"Salah al-Din gained control of Jerusalem on this date in 1187 CE, ending nearly nine decades of Crusader rule.",status:"Historical account",reference:"Ibn Abi Usaybi’ah · Literary History of Medicine",url:URL(string:"https://www.ncbi.nlm.nih.gov/books/NBK621360/?report=printable")!),
        HistoricalEvent(id:"hasan",month:9,day:15,era:"3 AH",title:"Birth of Hasan ibn Ali",note:"Traditional historical sources place the birth of Hasan, grandson of the Prophet ﷺ, on 15 Ramadan.",status:"Traditional date",reference:"Encyclopaedia Iranica · Hasan ibn Ali",url:URL(string:"https://www.iranicaonline.org/articles/hasan-b-ali/")!),
        HistoricalEvent(id:"badr",month:9,day:17,era:"2 AH",title:"Battle of Badr",note:"The early Muslim community at Madinah met the Quraysh at Badr. The event is traditionally dated to 17 Ramadan; historical chronologies can differ.",status:"Traditional historical date",reference:"Islamic Relief Worldwide · Battle of Badr",url:URL(string:"https://islamic-relief.org/giving/islamic-giving/ramadan/battle-of-badr/")!),
        HistoricalEvent(id:"arafah",month:12,day:9,era:"10 AH",title:"Revelation at Arafat",note:"Umar ibn al-Khattab reported that the passage in Quran 5:3 concerning completion of the religion was revealed while the Prophet ﷺ was at Arafat during Hajj.",status:"Hadith",reference:"Sahih al-Bukhari 45",url:URL(string:"https://sunnah.com/bukhari:45")!),
        HistoricalEvent(id:"farewell",month:12,day:10,era:"10 AH",title:"Farewell Pilgrimage address",note:"During the pilgrimage, the Prophet ﷺ addressed the people on the Day of Sacrifice, emphasizing the inviolability of people’s lives, property and dignity.",status:"Hadith",reference:"Sahih al-Bukhari 1742",url:URL(string:"https://sunnah.com/bukhari:1742")!)
    ]
    static func on(month: Int, day: Int) -> [HistoricalEvent] {
        events.filter { $0.month == month && $0.day == day }
    }
}
struct HistoryCard: View {
    let event: HistoricalEvent
    var body: some View {
        VStack(alignment:.leading, spacing:8) {
            HStack(alignment:.firstTextBaseline) {
                Text("\(event.day) \(HijriReading.months[event.month - 1]) · \(event.era)").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Spacer(minLength:4)
                Text(event.status).font(.caption2).padding(.horizontal,7).padding(.vertical,3).background(.quaternary, in:Capsule())
            }
            Text(event.title).font(.headline)
            Text(event.note).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            Link(event.reference + " ↗", destination:event.url).font(.caption)
        }.frame(maxWidth:.infinity,alignment:.leading).padding(14)
            .background(.quaternary.opacity(0.5), in:RoundedRectangle(cornerRadius:12))
    }
}
struct HijriHistoryView: View {
    let reading: HijriReading
    @State private var browse = false
    @State private var month = 7
    var body: some View {
        let current = HijriHistory.on(month:reading.month,day:reading.day)
        VStack(alignment:.leading,spacing:12) {
            Label("On this Hijri day", systemImage:"clock.arrow.circlepath").font(.title2.weight(.semibold))
            Text("Selected date: \(reading.day) \(reading.monthName) · \(reading.status)").font(.caption).foregroundStyle(.secondary)
            if current.isEmpty {
                Text("No sourced event for this date in the current collection.").font(.callout).foregroundStyle(.secondary)
            } else {
                ForEach(current) { HistoryCard(event:$0) }
            }
            DisclosureGroup("Explore historical dates",isExpanded:$browse) {
                VStack(alignment:.leading,spacing:10) {
                    Picker("Month",selection:$month) {
                        ForEach(1...12,id:\.self) { m in Text(HijriReading.months[m-1]).tag(m) }
                    }
                    let found = HijriHistory.events.filter { $0.month == month }
                    if found.isEmpty { Text("No entries for this month yet.").font(.callout).foregroundStyle(.secondary) }
                    ForEach(found) { HistoryCard(event:$0) }
                }.padding(.top,8)
            }.onAppear { month = reading.month }
            Text("A curated collection of anniversaries, with direct references. Traditional or disputed dates are labeled; the collection is not an exhaustive calendar or an instruction to observe particular days.").font(.caption).foregroundStyle(.secondary)
        }.padding(16).background(.regularMaterial,in:RoundedRectangle(cornerRadius:18))
    }
}
