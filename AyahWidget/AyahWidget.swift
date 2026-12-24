import WidgetKit
import AppIntents
import SwiftUI

struct VerseEntry: TimelineEntry {
    let date: Date
    let verse: Ayah?
}

struct VerseProvider: TimelineProvider {
    func placeholder(in context: Context) -> VerseEntry { VerseEntry(date: .now, verse: AyahCatalog.all.first) }
    func getSnapshot(in context: Context, completion: @escaping (VerseEntry) -> Void) {
        completion(VerseEntry(date: .now, verse: AyahCatalog.verse(on: .now)))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<VerseEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        var entries = [VerseEntry(date: now, verse: AyahCatalog.verse(on: now))]
        for offset in 1...14 {
            if let day = calendar.date(byAdding: .day, value: offset, to: today) {
                entries.append(VerseEntry(date: day, verse: AyahCatalog.verse(on: day)))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct VerseWidgetView: View {
    let entry: VerseEntry
    let language: ReadingLanguage
    @Environment(\.widgetFamily) private var family
    var body: some View {
        AyahCard(verse: entry.verse, language: language, compact: family == .systemSmall, large: family == .systemLarge)
            .containerBackground(for: .widget) {
                widgetBackgroundColor
            }
    }
}

struct EnglishAyahWidget: Widget {
    let kind = "Ayah.English"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: VerseProvider()) { VerseWidgetView(entry: $0, language: .english) }
            .configurationDisplayName("Daily Ayah · English")
            .description("A complete Quran verse every day, with English translation on medium and large widgets.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
struct UrduAyahWidget: Widget {
    let kind = "Ayah.Urdu"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: VerseProvider()) { VerseWidgetView(entry: $0, language: .urdu) }
            .configurationDisplayName("Daily Ayah · Urdu")
            .description("Arabic verse with Urdu translation on medium and large widgets.")
            .supportedFamilies(ReadingLanguage.publicUrduOnly ? [.systemSmall, .systemMedium, .systemLarge] : [.systemMedium, .systemLarge])
    }
}
@main struct AyahWidgets: WidgetBundle {
    var body: some Widget {
        #if !AYAH_PUBLIC_URDU
        EnglishAyahWidget()
        #endif
        UrduAyahWidget()
        HijriDateWidget()
        CombinedAyahWidget()
    }
}

enum WidgetTranslation: String, AppEnum {
    #if AYAH_PUBLIC_URDU
    case urdu, arabic
    #else
    case english, urdu, arabic
    #endif
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Translation"
    #if AYAH_PUBLIC_URDU
    static var caseDisplayRepresentations: [Self: DisplayRepresentation] = [.urdu: "Urdu", .arabic: "Arabic only"]
    static var defaultTranslation: Self { .urdu }
    var language: ReadingLanguage { self == .urdu ? .urdu : .arabic }
    #else
    static var caseDisplayRepresentations: [Self: DisplayRepresentation] = [.english: "English", .urdu: "Urdu", .arabic: "Arabic only"]
    static var defaultTranslation: Self { .english }
    var language: ReadingLanguage { switch self { case .english: .english; case .urdu: .urdu; case .arabic: .arabic } }
    #endif
}
struct HijriWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Local Hijri date"
    static var description = IntentDescription("Choose your region or calendar and adjust the date.")
    @Parameter(title: "Calendar", default: .kashmir) var method: HijriMethod
    @Parameter(title: "Day correction", default: .zero) var correction: HijriCorrection
    #if AYAH_PUBLIC_URDU
    @Parameter(title: "Translation", default: .urdu) var translation: WidgetTranslation
    #else
    @Parameter(title: "Translation", default: .english) var translation: WidgetTranslation
    #endif
}
struct HijriWidgetEntry: TimelineEntry {
    let date: Date
    let reading: HijriReading
    let method: HijriMethod
    let verse: Ayah?
    let language: ReadingLanguage
}
struct HijriWidgetProvider: AppIntentTimelineProvider {
    func entry(_ date: Date, _ configuration: HijriWidgetIntent) -> HijriWidgetEntry {
        HijriWidgetEntry(date: date, reading: HijriReading.make(date: date, method: configuration.method, correction: configuration.correction.rawValue), method: configuration.method, verse: AyahCatalog.verse(on: date), language: configuration.translation.language)
    }
    func placeholder(in context: Context) -> HijriWidgetEntry { entry(.now, HijriWidgetIntent()) }
    func snapshot(for configuration: HijriWidgetIntent, in context: Context) async -> HijriWidgetEntry { entry(.now, configuration) }
    func timeline(for configuration: HijriWidgetIntent, in context: Context) async -> Timeline<HijriWidgetEntry> {
        let now = Date()
        let c = Calendar.current
        let today = c.startOfDay(for: now)
        let entries = [entry(now, configuration)] + (1...14).compactMap { c.date(byAdding: .day, value: $0, to: today).map { entry($0, configuration) } }
        return Timeline(entries: entries, policy: .atEnd)
    }
}
struct HijriDateWidget: Widget {
    let kind = "Ayah.Hijri"
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: HijriWidgetIntent.self, provider: HijriWidgetProvider()) { entry in
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "moon.stars")
                    Spacer()
                    Text(entry.method.name)
                }.font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Text("\(entry.reading.day)").font(.system(size: 39, weight: .medium, design: .serif))
                Text("\(entry.reading.monthName) \(entry.reading.year) AH").font(.headline).minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                Text(entry.reading.status).font(.caption2).foregroundStyle(.secondary)
                Text(entry.date.formatted(.dateTime.day().month(.abbreviated))).font(.caption2).foregroundStyle(.secondary)
            }.containerBackground(for: .widget) { widgetBackgroundColor }
        }.configurationDisplayName("Hijri Date").description("A local reference or estimated Hijri date, with adjustable day correction.").supportedFamilies([.systemSmall, .systemMedium])
    }
}
struct CombinedAyahWidget: Widget {
    let kind = "Ayah.Combined"
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: HijriWidgetIntent.self, provider: HijriWidgetProvider()) { entry in
            VStack(spacing: 4) {
                HStack {
                    Image(systemName: "moon.stars")
                    Text(entry.reading.title).fontWeight(.semibold)
                    Spacer()
                    Text(entry.reading.status)
                }.font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.7)
                AyahCard(verse: entry.verse, language: entry.language)
            }.containerBackground(for: .widget) { widgetBackgroundColor }
        }.configurationDisplayName("Ayah & Hijri").description("Today's complete ayah with a configurable Hijri date.").supportedFamilies(ReadingLanguage.publicUrduOnly ? [.systemSmall, .systemMedium, .systemLarge] : [.systemMedium, .systemLarge])
    }
}

private var widgetBackgroundColor: Color {
    #if os(macOS)
    Color(nsColor: .windowBackgroundColor)
    #else
    Color(uiColor: .systemBackground)
    #endif
}
