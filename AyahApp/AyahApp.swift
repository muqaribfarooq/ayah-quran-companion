import SwiftUI
import Combine
import WidgetKit
@main struct AyahApp: App {
    var body: some Scene {
        #if os(macOS)
        WindowGroup("Ayah") { ReaderView() }.defaultSize(width: 780, height: 660)
        #else
        WindowGroup("Ayah") { ReaderView() }
        #endif
    }
}
struct ReaderView: View {
    @AppStorage("readingLanguage") private var language = ReadingLanguage.defaultLanguage
    @AppStorage("hijriMethod") private var method = HijriMethod.kashmir
    @AppStorage("hijriCorrection") private var correction = 0
    @AppStorage("bookmarks") private var bookmarks = ""
    @State private var offset = 0
    @State private var now = Date()
    @State private var detail: Ayah?
    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    private var verses: [Ayah] { AyahCatalog.all }
    private var verse: Ayah? {
        guard let i = AyahCatalog.index(on: now, count: verses.count) else { return nil }
        return verses[(i + offset + verses.count) % verses.count]
    }
    private var reading: HijriReading { HijriReading.make(date: now, method: method, correction: correction) }
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Ayah").font(.system(size: 30, weight: .semibold, design: .serif))
                    Text("A quiet moment with the Quran").foregroundStyle(.secondary)
                }
                Spacer()
                Picker("Translation", selection: $language) {
                    ForEach(ReadingLanguage.available) { Text($0.rawValue).tag($0) }
                }.frame(width: 180)
            }.padding(20)
            Divider()
            TabView {
                daily.tabItem { Label("Today", systemImage: "sun.max") }
                QuranBrowser(language: language, bookmarks: $bookmarks).tabItem { Label("Quran", systemImage: "book") }
                hijri.tabItem { Label("Hijri", systemImage: "calendar") }
                QuranBrowser(language: language, bookmarks: $bookmarks, bookmarksOnly: true).tabItem { Label("Saved", systemImage: "bookmark") }
                AboutAyahView().tabItem { Label("About", systemImage: "info.circle") }
            }
        }
            #if os(macOS)
            .frame(minWidth: 640, minHeight: 560)
            #endif
            .tint(.teal)
            .onAppear { if !ReadingLanguage.available.contains(language) { language = .defaultLanguage } }
            .onReceive(timer) { now = $0 }
            .sheet(item: $detail) { v in VerseDetail(verse: v, language: language, bookmarks: $bookmarks) }
    }
    var daily: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(now.formatted(.dateTime.weekday(.wide).day().month(.wide).year())).font(.caption).foregroundStyle(.secondary)
                    Text(reading.title).font(.title3.weight(.semibold))
                }
                Spacer()
                Text("\(method.name) · \(reading.status)").font(.caption).foregroundStyle(.secondary)
            }
            AyahCard(verse: verse, language: language, large: true, heading: offset == 0 ? "AYAH OF THE DAY" : "QURAN REFLECTION").padding(24)
                .frame(maxWidth: .infinity, minHeight: 260)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
            HStack {
                Button { offset = (offset - 1 + max(verses.count, 1)) % max(verses.count, 1) } label: { Label("Previous", systemImage: "chevron.left") }
                Button("Today") { offset = 0; now = Date(); WidgetCenter.shared.reloadAllTimelines() }
                Button { offset = (offset + 1) % max(verses.count, 1) } label: { Label("Next", systemImage: "chevron.right") }
                Spacer()
                if let verse {
                    Button { toggleBookmark(verse.id, in: &bookmarks) } label: { Label(bookmarks.split(separator: ",").contains(Substring(verse.id)) ? "Saved" : "Save", systemImage: "bookmark") }
                    Button("Verse details") { detail = verse }
                }
            }
            Divider()
            #if os(macOS)
            Text("Desktop: right-click wallpaper → Edit Widgets → Ayah. To change the calendar on your widget, right-click it → Edit Widget.").font(.callout).foregroundStyle(.secondary)
            #else
            Text("Touch and hold the Home Screen, choose Edit → Add Widget → Ayah. Touch and hold a widget to edit its calendar.").font(.callout).foregroundStyle(.secondary)
            #endif
            HStack {
                Link("Arabic: Tanzil Project", destination: URL(string: "https://tanzil.net")!)
                Spacer()
                if ReadingLanguage.publicUrduOnly { Link("Urdu · QuranEnc v1.1.3", destination: URL(string: "https://quranenc.com/ur/browse/urdu_junagarhi")!) } else { Link("Pickthall / Jalandhry translations", destination: URL(string: "https://tanzil.net/trans/")!) }
            }.font(.caption)
        }.padding(22)
        }
    }
    var hijri: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Hijri calendar").font(.system(size: 30, weight: .semibold, design: .serif))
                VStack(spacing: 9) {
                    Image(systemName: "moon.stars").font(.system(size: 32)).foregroundStyle(.secondary)
                    Text(reading.title).font(.system(size: 38, weight: .semibold, design: .serif))
                    Text(now.formatted(date: .complete, time: .omitted)).foregroundStyle(.secondary)
                    Text("\(method.name) · \(reading.status)").font(.caption.weight(.medium))
                }.frame(maxWidth: .infinity).padding(26).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
                HijriHistoryView(reading: reading)
                GroupBox("Calendar source and adjustment") {
                    VStack(alignment: .leading, spacing: 14) {
                        Picker("Method / region", selection: $method) {
                            ForEach(HijriMethod.allCases) { Text($0.name).tag($0) }
                        }
                        Stepper("Day correction: \(correction > 0 ? "+" : "")\(correction)", value: $correction, in: -2...2)
                        Button("Reset correction") { correction = 0 }
                        if let source = method.source { Link("Read the Rajab 1448 sighting announcement ↗", destination: source) }
                        Text("Kashmir and Pakistan: 1 Rajab = 11 December 2026. UK (ICOUK): 12 December 2026. The dated references cover days 1–29 only; later months fall back to calculated estimates. Adjust independently to match your local authority.").font(.caption).foregroundStyle(.secondary)
                        Text("Dates follow your Mac's civil day (midnight), not automatic sunset rollover. After Maghrib, local observance may already be a day ahead. This app does not announce Ramadan or Eid.").font(.caption).foregroundStyle(.secondary)
                        Text("Widget settings are independent: right-click the Hijri widget → Edit Widget.").font(.caption).foregroundStyle(.secondary)
                    }.padding(8)
                }
            }.padding(22)
        }
    }
}

struct AboutAyahView: View {
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                HStack(alignment:.top) {
                    Image("AyahBrand").resizable().scaledToFit().frame(width:78,height:78).accessibilityLabel("Ayah logo")
                    VStack(alignment:.leading,spacing:4) {
                        Text("Ayah").font(.system(size:32,weight:.semibold,design:.serif))
                        Text("Version " + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.4.1")).foregroundStyle(.secondary)
                        Text("Created by Muqarib Farooq").font(.caption)
                        Link("@muqaribfarooq on GitHub", destination: URL(string:"https://github.com/muqaribfarooq")!).font(.caption)
                        Link("Ayah source repository ↗", destination: URL(string:"https://github.com/muqaribfarooq/ayah-quran-companion")!).font(.caption)
                    }
                    Spacer()
                }
                GroupBox("Built for quiet reading") {
                    VStack(alignment:.leading,spacing:8) {
                        Text(ReadingLanguage.publicUrduOnly ? "Public Arabic & Urdu edition · 114 surahs · 6,236 indexed verses." : "114 surahs · 6,236 indexed verses · Arabic, Urdu and English.")
                        if ReadingLanguage.publicUrduOnly { Text("Urdu: Muhammad Ibrahim Junagarhi, supervised by the Rowwad Translation Center. The QuranEnc edition preserves all translation text and footnotes. English is not bundled.").foregroundStyle(.secondary) }
                        Text("Native SwiftUI, WidgetKit and App Intents. Reading works offline. No account, ads, analytics or location permission.")
                        Text("Bookmarks and preferences remain on this device.")
                    }.font(.callout).frame(maxWidth:.infinity,alignment:.leading).padding(8)
                }
                GroupBox("Sources and limitations") {
                    VStack(alignment:.leading,spacing:10) {
                        Link("Tanzil Project · Arabic text license",destination:URL(string:"https://tanzil.net/docs/Text_License")!)
                        if ReadingLanguage.publicUrduOnly {
                            Link("Urdu: Muhammad Ibrahim Junagarhi · QuranEnc.com v1.1.3",destination:URL(string:"https://quranenc.com/ur/browse/urdu_junagarhi")!)
                            Link("QuranEnc redistribution terms",destination:URL(string:"https://quranenc.com/en/home/about/terms-policies")!)
                        } else { Link("Pickthall and Jalandhry · translation terms",destination:URL(string:"https://tanzil.net/trans/")!) }
                        Link("AlQuran Cloud · surah metadata",destination:URL(string:"https://alquran.cloud/api")!)
                        Text("Translations are interpretations of the Quran. Sighting references are dated; calculated dates and manual adjustments are labeled and are not an official announcement. History is a selected, sourced collection.")
                    }.font(.callout).frame(maxWidth:.infinity,alignment:.leading).padding(8)
                }
            }.padding(24)
        }
    }
}
