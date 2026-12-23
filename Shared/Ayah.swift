import Foundation

struct Ayah: Codable, Identifiable, Equatable {
    let id: String
    let surah: String
    let arabic: String
    let english: String
    let urdu: String
    let surahNumber: Int?
    let ayahNumber: Int?
    let surahArabic: String?
    let revelation: String?
    let surahAyahs: Int?
}

struct AyahCatalog: Decodable {
    let notice: String
    let source: String
    let verses: [Ayah]
    static let all: [Ayah] = {
        guard let url = Bundle.main.url(forResource: "Ayahs", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let catalog = try? JSONDecoder().decode(AyahCatalog.self, from: data) else { return [] }
        return catalog.verses
    }()
    static func index(on date: Date, count: Int, calendar: Calendar = .current) -> Int? {
        guard count > 0 else { return nil }
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let day = gregorian.startOfDay(for: date)
        let anchor = gregorian.date(from: DateComponents(year: 2020, month: 1, day: 1)) ?? day
        let n = gregorian.dateComponents([.day], from: anchor, to: day).day ?? 0
        return (n % count + count) % count
    }
    static func verse(on date: Date) -> Ayah? {
        guard let index = index(on: date, count: all.count) else { return nil }
        return all[index]
    }
}

enum ReadingLanguage: String, CaseIterable, Identifiable {
    case english = "English", urdu = "Urdu", arabic = "Arabic only"
    var id: String { rawValue }
    func translation(_ verse: Ayah) -> String? {
        switch self { case .english: return verse.english; case .urdu: return verse.urdu; case .arabic: return nil }
    }
}
