# Install Ayah on your Mac

Public beta, no Xcode required: `brew install --cask muqaribfarooq/ayah/ayah`. See [the current Arabic + Urdu DMG](https://github.com/muqaribfarooq/ayah-quran-companion/releases/tag/v2.4.1-beta). This ad-hoc signed beta is not notarized.

## Private multilingual local development build

Requires macOS 14+ and Xcode. Download the source ZIP or clone the repository, unzip, and open Terminal in the project folder. Review the data terms in DATA_SOURCES.md. For non-commercial offline use:

```sh
python3 Scripts/prepare_data.py --accept-terms
open Ayah.xcodeproj
```

Select scheme Ayah and destination My Mac, then Run (Command-R). When the app launches, right-click your wallpaper, select Edit Widgets and look for Ayah. The app includes English, Urdu, Hijri and combined widgets. Right-click the Hijri/combined widget and choose Edit Widget to set the local reference and day correction.

The public Arabic + Urdu Mac beta is a separate ad-hoc signed preview, without English. See [GitHub Releases](https://github.com/muqaribfarooq/ayah-quran-companion/releases). It is not notarized, and macOS may prevent launch or widget loading. A future stable Mac release should be Developer ID signed and notarized. Do not turn Gatekeeper off to install this app.

## Generate your own DMG from Terminal
If starting from scratch, install and open full Xcode once, ensure Git and Python 3 are available, review [data terms](../DATA_SOURCES.md), and run the following in a directory where you want a new clone:

```sh
git clone https://github.com/muqaribfarooq/ayah-quran-companion.git &&
cd ayah-quran-companion &&
bash Scripts/build_mac_dmg.sh --accept-terms &&
open dist/Ayah-Mac-Local-Test.dmg
```

Drag Ayah into Applications. This is a local build, not a prebuilt download. If you already have the source folder, just run:

```sh
bash Scripts/build_mac_dmg.sh --accept-terms
```

After reviewing the data terms, the script downloads/validates the original editions, compiles a universal app, creates a compressed DMG, mounts it read-only to verify the app and widget and saves it to `dist/Ayah-Mac-Local-Test.dmg`. No existing installation is modified. This local development-signed package is not a notarized public binary; do not redistribute its translations.

## Homebrew source builder (beta, optional developer tool)

This project's repository doubles as a third-party Homebrew tap. On macOS 14+, install full Xcode, open it once to complete setup, and run:

```sh
brew tap muqaribfarooq/ayah-source https://github.com/muqaribfarooq/ayah-quran-companion.git &&
brew install muqaribfarooq/ayah-source/ayah-builder
```

Homebrew installs the checksum-pinned source and the `ayah-build` command (with Python 3.13). It does not download or install a compiled Ayah app. Review the [Quran data terms](../DATA_SOURCES.md) for non-commercial use; then, from a writable directory, run:

```sh
ayah-build --accept-terms && open Ayah-Mac-Local-Test.dmg
```

Drag Ayah into Applications, then add its widgets. The command builds and verifies the app locally from original sources, without replacing an existing DMG or installed app. The package is a third-party **source builder beta**, not an official Homebrew cask or signed public binary. The portable wrapper tests pass; full Homebrew installation on a Mac still needs verification. The same underlying DMG builder was previously tested on macOS. To remove the helper: `brew uninstall muqaribfarooq/ayah-source/ayah-builder` (this will not remove an Ayah app you copied manually).


## Build the public Arabic + Urdu Mac beta

```sh
bash Scripts/build_mac_dmg.sh --accept-terms --public-urdu
```

The output is `dist/Ayah-Mac-Public-Beta.dmg`. The build obtains the explicitly redistributable QuranEnc Junagarhi Urdu edition, not English. The app and widget are verified before the DMG is saved.
