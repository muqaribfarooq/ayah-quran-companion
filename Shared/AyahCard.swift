import SwiftUI

struct AyahCard: View {
    let verse: Ayah?
    var language: ReadingLanguage = .english
    var compact = false
    var large = false
    var heading = "AYAH OF THE DAY"
    var body: some View {
        if let verse {
            VStack(spacing: compact ? 7 : 8) {
                HStack(spacing: 6) {
                    Image(systemName: "book.closed")
                    Text(heading).tracking(1.5)
                    Spacer(minLength: 3)
                    Text(verse.id).monospacedDigit()
                }
                .font(.system(size: compact ? 8 : 10, weight: .semibold))
                .foregroundStyle(.secondary)
                Spacer(minLength: 2)
                Text(verse.arabic)
                    .font(.system(size: large ? 33 : compact ? 23 : 25, weight: .regular))
                    .environment(\.layoutDirection, .rightToLeft)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.55)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                if !compact, let translation = language.translation(verse) {
                    Text(translation)
                        .font(.system(size: large ? 15 : 12))
                        .multilineTextAlignment(.center)
                        .environment(\.layoutDirection, language == .urdu ? .rightToLeft : .leftToRight)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
                Spacer(minLength: 2)
                HStack(spacing: 5) {
                    Text(verse.surah).fontWeight(.medium)
                    Spacer(minLength: 2)
                    Text(ReadingLanguage.publicEnglishOnly && !compact && language == .english ? "ClearQuran.com · Tanzil.net" : "Tanzil.net")
                }
                .font(.system(size: compact ? 9 : 10))
                .foregroundStyle(.secondary)
            }
            .padding(compact ? 4 : 5)
        } else {
            VStack(spacing: 10) {
                Image(systemName: "book.closed")
                Text("Ayah unavailable")
                Text("Open Ayah to check the data.").font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}
