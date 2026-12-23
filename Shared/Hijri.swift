import Foundation
import AppIntents

enum HijriMethod: String, AppEnum, CaseIterable, Identifiable {
    case kashmir, pakistan, unitedKingdom, civil, ummAlQura
    var id: String { rawValue }
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Hijri calendar"
    static var caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .kashmir: "Kashmir · local sighting", .pakistan: "Pakistan · local sighting",
        .unitedKingdom: "UK · ICOUK sighting", .civil: "Tabular (calculated)", .ummAlQura: "Umm al-Qura (calendar)"
    ]
    var name: String {
        switch self {
        case .kashmir: "Kashmir"
        case .pakistan: "Pakistan"
        case .unitedKingdom: "UK (ICOUK)"
        case .civil: "Tabular"
        case .ummAlQura: "Umm al-Qura"
        }
    }
    var anchorDay: Int? {
        switch self { case .kashmir, .pakistan: 11; case .unitedKingdom: 12; default: nil }
    }
    var source: URL? {
        switch self {
        case .kashmir: URL(string: "https://srinagarnews.net/10/12/2026/rajab-crescent-sighted-in-j-holy-month-to-begin-from-friday/")
        case .pakistan: URL(string: "https://www.app.com.pk/national/rajab-moon-sighted-first-rajab-on-friday/")
        case .unitedKingdom: URL(string: "https://mail.moonsighting.org.uk/moon/sighting-reports/report-1448-07.html")
        default: nil
        }
    }
}
enum HijriCorrection: Int, AppEnum, CaseIterable, Identifiable {
    case minusTwo = -2, minusOne = -1, zero = 0, plusOne = 1, plusTwo = 2
    var id: Int { rawValue }
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Day correction"
    static var caseDisplayRepresentations: [Self: DisplayRepresentation] = [.minusTwo: "−2 days", .minusOne: "−1 day", .zero: "No correction", .plusOne: "+1 day", .plusTwo: "+2 days"]
}
struct HijriReading: Equatable {
    let day: Int
    let month: Int
    let year: Int
    let verifiedReference: Bool
    let manual: Bool
    static let months = ["Muharram", "Safar", "Rabi al-Awwal", "Rabi al-Thani", "Jumada al-Awwal", "Jumada al-Thani", "Rajab", "Sha’ban", "Ramadan", "Shawwal", "Dhu al-Qi’dah", "Dhu al-Hijjah"]
    var monthName: String { Self.months.indices.contains(month - 1) ? Self.months[month - 1] : "Hijri" }
    var title: String { "\(day) \(monthName) \(year) AH" }
    var status: String { manual ? "Manually adjusted" : verifiedReference ? "Dated sighting reference" : "Calculated estimate" }
    static func make(date: Date, method: HijriMethod, correction: Int, timeZone: TimeZone = .current) -> Self {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = timeZone
        let today = gregorian.startOfDay(for: date)
        let shift = min(2, max(-2, correction))
        let effective = gregorian.date(byAdding: .day, value: shift, to: today) ?? today
        if let start = method.anchorDay, let anchor = gregorian.date(from: DateComponents(year: 2026, month: 12, day: start)) {
            let elapsed = gregorian.dateComponents([.day], from: anchor, to: effective).day ?? -1
            if (0...28).contains(elapsed) {
                return Self(day: elapsed + 1, month: 7, year: 1448, verifiedReference: true, manual: shift != 0)
            }
        }
        var hijri = Calendar(identifier: method == .ummAlQura ? .islamicUmmAlQura : .islamicCivil)
        hijri.timeZone = timeZone
        let parts = hijri.dateComponents([.day, .month, .year], from: effective)
        return Self(day: parts.day ?? 1, month: parts.month ?? 1, year: parts.year ?? 1448, verifiedReference: false, manual: shift != 0)
    }
}
