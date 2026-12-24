#!/bin/bash
# Build a local, non-commercial Mac installer from the public source.
set -euo pipefail
if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Run this on a Mac with Xcode installed." >&2; exit 2
fi
if [[ "${1:-}" != "--accept-terms" || $# -gt 2 || ( $# -eq 2 && "${2:-}" != "--public-urdu" ) ]]; then
  cat >&2 <<'HELP'
Review the source terms before building:
  https://tanzil.net/docs/Text_License
  https://tanzil.net/trans/
For your local non-commercial test build:
  bash Scripts/build_mac_dmg.sh --accept-terms
For the public Arabic + Urdu beta: bash Scripts/build_mac_dmg.sh --accept-terms --public-urdu
Requires Xcode and Python 3.
HELP
  exit 2
fi
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
xcodebuild -version >/dev/null || { echo "Install Xcode and open it once." >&2; exit 1; }
command -v python3 >/dev/null || { echo "Python 3 is required." >&2; exit 1; }
mkdir -p dist
public=0
flags=()
profile=()
volume="Ayah (Local Test)"
out="$root/dist/Ayah-Mac-Local-Test.dmg"
if [[ "${2:-}" == "--public-urdu" ]]; then
  public=1
  flags=("SWIFT_ACTIVE_COMPILATION_CONDITIONS=AYAH_PUBLIC_URDU")
  profile=(--public-urdu)
  volume="Ayah (Public Beta)"
  out="$root/dist/Ayah-Mac-Public-Beta.dmg"
fi
if [[ -e "$out" ]]; then
  echo "A DMG already exists at $out. Move it before making another." >&2; exit 1
fi
work="$(mktemp -d "${TMPDIR:-/tmp}/ayah-build.XXXXXXXX")"
mount="$work/mount"
mounted=0
cleanup(){
  if [[ "$mounted" == 1 ]]; then
    hdiutil detach "$mount" >/dev/null 2>&1 || { echo "Unmount $mount manually; leaving temporary build in $work" >&2; return; }
  fi
  rm -rf "$work"
}
trap cleanup EXIT
python3 Scripts/prepare_data.py --accept-terms ${profile[@]+"${profile[@]}"}
echo "Building universal Mac app (Apple Silicon and Intel)..."
if ! xcodebuild -project Ayah.xcodeproj -scheme Ayah -sdk macosx -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath "$work/build" \
  ARCHS='arm64 x86_64' ONLY_ACTIVE_ARCH=NO ${flags[@]+"${flags[@]}"} > "$work/build.log" 2>&1; then
  tail -70 "$work/build.log" >&2; exit 1
fi
app="$work/build/Build/Products/Release/Ayah.app"
codesign --verify --deep --strict "$app"
for bin in "$app/Contents/MacOS/Ayah" "$app/Contents/PlugIns/AyahWidget.appex/Contents/MacOS/AyahWidget"; do
  archs="$(xcrun lipo -archs "$bin")"
  case " $archs " in *" arm64 "*) ;; *) echo "Missing arm64 slice" >&2; exit 1;; esac
  case " $archs " in *" x86_64 "*) ;; *) echo "Missing x86_64 slice" >&2; exit 1;; esac
done
mkdir "$work/staging" "$mount"
ditto "$app" "$work/staging/Ayah.app"
ln -s /Applications "$work/staging/Applications"
cat > "$work/staging/Read Me.txt" <<'NOTICE'
Ayah — local development test build
This disk image was built on your Mac from the public source and includes local non-commercial Quran translations. It is not a notarized public release.
Open the included app on your own Mac or copy it into Applications. If Ayah is already installed, keep your existing copy until you are ready to update. Do not disable system security protections.
Source: https://github.com/muqaribfarooq/ayah-quran-companion
NOTICE
if [[ "$public" == 1 ]]; then
  cat > "$work/staging/Read Me.txt" <<'PUBLIC'
Ayah 2.4.1 — public Arabic + Urdu macOS beta
Arabic: Tanzil Project, unchanged and attributed. Urdu: Muhammad Ibrahim Junagarhi, QuranEnc.com v1.1.3, supervised by Rowwad Translation Center. Translation and footnotes unchanged. English is not bundled.
This universal app is ad-hoc signed, not notarized. macOS Gatekeeper may block opening it or its widget; do not disable system security protections. A signed public release is planned.
Source: https://github.com/muqaribfarooq/ayah-quran-companion
PUBLIC
fi
hdiutil create -volname "$volume" -srcfolder "$work/staging" -format UDZO "$work/Ayah.dmg" >/dev/null
hdiutil verify "$work/Ayah.dmg" >/dev/null
hdiutil attach -nobrowse -readonly -mountpoint "$mount" "$work/Ayah.dmg" >/dev/null
mounted=1
codesign --verify --deep --strict "$mount/Ayah.app"
test -d "$mount/Ayah.app/Contents/PlugIns/AyahWidget.appex"
test -f "$mount/Ayah.app/Contents/Resources/QuranLibrary.json"
test -L "$mount/Applications"
if [[ "$public" == 1 ]]; then
  python3 -c 'import json,sys,pathlib; p=pathlib.Path(sys.argv[1]); files=[p/"Contents/Resources/QuranLibrary.json",p/"Contents/Resources/Ayahs.json",p/"Contents/PlugIns/AyahWidget.appex/Contents/Resources/Ayahs.json"]; rows=[json.loads(f.read_text())["verses"] for f in files]; assert [len(v) for v in rows]==[6236,25,25]; assert all(x["arabic"] and not x["english"] and x["urdu"] for v in rows for x in v); print("Verified Arabic + Urdu data and no English in app and widget.")' "$mount/Ayah.app"
fi
hdiutil detach "$mount" >/dev/null
mounted=0
mv "$work/Ayah.dmg" "$out"
shasum -a 256 "$out"
echo "Verified DMG: $out"
echo "No app was installed, no existing installation was changed, and no binary was uploaded."
