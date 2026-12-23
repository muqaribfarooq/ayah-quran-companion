# Install Ayah on your Mac (local development build)

Requires macOS 14+ and Xcode. Download the source ZIP or clone the repository, unzip, and open Terminal in the project folder. Review the data terms in DATA_SOURCES.md. For non-commercial offline use:

```sh
python3 Scripts/prepare_data.py --accept-terms
open Ayah.xcodeproj
```

Select scheme Ayah and destination My Mac, then Run (Command-R). When the app launches, right-click your wallpaper, select Edit Widgets and look for Ayah. The app includes English, Urdu, Hijri and combined widgets. Right-click the Hijri/combined widget and choose Edit Widget to set the local reference and day correction.

A ready-made downloadable Mac binary is not currently offered. A future public Mac release should be Developer ID signed and notarized; translation reuse rights must also be verified. Do not turn Gatekeeper off to install this app.
