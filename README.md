# Ayah | Quran companion for Mac & iPad

A quiet, native Quran reader and desktop/Home Screen widget. Created by **[Muqarib Farooq](https://github.com/muqaribfarooq)**.

![Ayah icon](Artwork/AyahLogo.png)

## Public macOS edition (2.4.1 beta)

**Arabic + Urdu public edition:** 6,236 unchanged Arabic ayahs with QuranEnc Junagarhi Urdu, Arabic/Urdu search and bookmarks, daily ayah widget, adjustable Hijri calendar and combined widget, and sourced Hijri history. Urdu is Muhammad Ibrahim Junagarhi, QuranEnc.com v1.1.3, developed under the supervision of the Rowwad Translation Center. Translation text and its footnotes are unchanged. The public edition excludes English. The full multilingual source build remains available for personal non-commercial use.

The prebuilt Mac beta is ad-hoc signed, not notarized, and may be blocked by Gatekeeper on other Macs; this is not a guaranteed one-click installation. Do not disable system security. See [GitHub Releases](https://github.com/muqaribfarooq/ayah-quran-companion/releases).

## Features (full local source edition)
- Daily offline ayah widgets in Arabic, English and Urdu; separate Hijri date and combined widget.
- Full Quran reader (114 surahs / 6,236 verses), multilingual search, verse information, bookmarks, exact reference search, copy ayah and continue reading.
- Adjustable Hijri calendar: Kashmir, Pakistan and UK dated sighting references, tabular or Umm al-Qura estimates; ±2 days correction. Manual adjustment and estimate labels, not a live sighting service or automatic sunset date.
- Sourced Islamic historical anniversaries within the Hijri section, with uncertainty labels and honest empty states.
- Offline by design: no analytics, sign-in, advertisements or third-party SDKs.

## Download and build
| Platform | Source download | Installation |
| --- | --- | --- |
| macOS | [ZIP source for Mac](https://github.com/muqaribfarooq/ayah-quran-companion/archive/refs/heads/main.zip) | [Build on Mac](Docs/INSTALL_MAC.md) |
| iPadOS | [ZIP source for iPad](https://github.com/muqaribfarooq/ayah-quran-companion/archive/refs/heads/main.zip) | [Build on your iPad](Docs/INSTALL_IPAD.md) |

Both links download the same universal Xcode project, not a pre-signed app binary. The separate public Arabic + Urdu Mac beta includes QuranEnc Junagarhi Urdu but no English. Developer ID signing and notarization, and real iPad testing, remain pending.

## Install the public beta on Mac

```bash
brew install --cask muqaribfarooq/ayah/ayah
```

No Xcode or manual source build required. The cask copies the compiled universal app to Applications; this beta is not notarized and macOS may block launch or widget loading. [Homebrew tap](https://github.com/muqaribfarooq/homebrew-ayah) · [Release](https://github.com/muqaribfarooq/ayah-quran-companion/releases/tag/v2.4.1-beta).

## Quick install from Terminal (Mac, private multilingual source build)

Requires full Xcode (open it once to finish setup), Python 3, Git and macOS 14 or later. Read the [data sources and terms](DATA_SOURCES.md) before accepting them for local non-commercial use. Clone into a new folder, build the verified local DMG, and open it:

```sh
git clone https://github.com/muqaribfarooq/ayah-quran-companion.git &&
cd ayah-quran-companion &&
bash Scripts/build_mac_dmg.sh --accept-terms &&
open dist/Ayah-Mac-Local-Test.dmg
```

Drag Ayah into Applications, then open it and add the widgets from Edit Widgets. If you already have Ayah installed, keep that copy until you choose to replace it. This builds the app on your own Mac; it does not download a prebuilt app, and no ChatGPT subscription is required.

## Homebrew source builder (beta, optional developer tool)

This project's repository doubles as a third-party Homebrew tap. On macOS 14+, install full Xcode, open it once to complete setup, and run:

```sh
brew tap muqaribfarooq/ayah-source https://github.com/muqaribfarooq/ayah-quran-companion.git &&
brew install muqaribfarooq/ayah-source/ayah-builder
```

Homebrew installs the checksum-pinned source and the `ayah-build` command (with Python 3.13). It does not download or install a compiled Ayah app. Review the [Quran data terms](DATA_SOURCES.md) for non-commercial use; then, from a writable directory, run:

```sh
ayah-build --accept-terms && open Ayah-Mac-Local-Test.dmg
```

Drag Ayah into Applications, then add its widgets. The command builds and verifies the app locally from original sources, without replacing an existing DMG or installed app. The package is a third-party **source builder beta** for the earlier 2.3 multilingual personal build, not the Arabic + Urdu public binary or an official Homebrew cask. The portable wrapper tests pass; full Homebrew installation on a Mac still needs verification. The same underlying DMG builder was previously tested on macOS. To remove the helper: `brew uninstall muqaribfarooq/ayah-source/ayah-builder` (this will not remove an Ayah app you copied manually).

## Build your local copy (free)
Requires macOS with Xcode and Python 3. The app supports macOS 14+ and iPadOS 17+.

1. Clone/download this source folder. Review the [Tanzil Arabic text license](https://tanzil.net/docs/Text_License) and [translation terms](https://tanzil.net/trans/) before proceeding. The included preparation route is for non-commercial use.
2. In the project directory run:
   ```sh
   python3 Scripts/prepare_data.py --accept-terms
   ```
   This downloads source content once, verifies SHA-256 and verse IDs, and creates local ignored JSON files. Quran display text is not modified. If an upstream edition changes, the script stops rather than silently accepting it.
3. Open Ayah.xcodeproj in Xcode. Select Ayah and My Mac, then Run. Right-click the desktop, choose Edit Widgets, and search Ayah.
4. For iPad, connect your own iPad, choose it in Xcode, select the same personal development team for app and widget targets under Signing & Capabilities, then Run. Xcode may require Developer Mode. On the Home Screen, touch and hold, choose Edit → Add Widget → Ayah. The physical iPad has not yet been tested.
5. Right-click (Mac) / touch and hold (iPad) the Hijri or combined widget to edit its calendar settings independently.

### Prefer a local DMG?
After installing Xcode and reviewing the non-commercial data terms, use `bash Scripts/build_mac_dmg.sh --accept-terms`. It creates and verifies a local-only universal Mac disk image, without modifying your installed app.

## Rebuild the public Arabic + Urdu beta

From this source directory (full Xcode required), after reviewing the Arabic text license:

```sh
bash Scripts/build_mac_dmg.sh --accept-terms --public-urdu
```

The separate profile downloads verified original Arabic text and QuranEnc Junagarhi Urdu, and verifies that the app and widget contain no English. Output: `dist/Ayah-Mac-Public-Beta.dmg`.

## Verification
The native Apple Silicon Mac app was installed and launched; the iPad simulator SDK and unsigned arm64 physical-device build compiled. No iPad simulator runtime or physical iPad was available to test the UI. Native Swift tests cover local Hijri dates, correction, expired reference fallback, historical lookup and complete Quran data decoding. Run:
```sh
xcrun swiftc -parse-as-library Shared/Ayah.swift Shared/Hijri.swift AyahApp/Library.swift Tests/HijriCheck.swift -o /tmp/AyahTests
/tmp/AyahTests AyahApp/QuranLibrary.json
```

## Distribution
This is not an App Store release. The full multilingual build generated locally is for personal non-commercial use. The public Arabic + Urdu beta is ad-hoc signed and not notarized; Developer ID signing and notarization are required for a dependable consumer release. Public iPad distribution requires the appropriate Apple Developer Program distribution route. Do not disable Gatekeeper. Review all translation reuse rights before publishing any compiled binary containing them.

[Data sources and terms](DATA_SOURCES.md) · [Privacy](PRIVACY.md) · [Contributing](CONTRIBUTING.md). Original app source code and project artwork are [MIT licensed](LICENSE); third-party Quran text, translations and metadata are not covered by MIT and are excluded from this repository.
