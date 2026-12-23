# Install Ayah on your Mac (local development build)

Requires macOS 14+ and Xcode. Download the source ZIP or clone the repository, unzip, and open Terminal in the project folder. Review the data terms in DATA_SOURCES.md. For non-commercial offline use:

```sh
python3 Scripts/prepare_data.py --accept-terms
open Ayah.xcodeproj
```

Select scheme Ayah and destination My Mac, then Run (Command-R). When the app launches, right-click your wallpaper, select Edit Widgets and look for Ayah. The app includes English, Urdu, Hijri and combined widgets. Right-click the Hijri/combined widget and choose Edit Widget to set the local reference and day correction.

A ready-made downloadable Mac binary is not currently offered. A future public Mac release should be Developer ID signed and notarized; translation reuse rights must also be verified. Do not turn Gatekeeper off to install this app.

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
