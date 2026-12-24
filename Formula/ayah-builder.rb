require "shellwords"

class AyahBuilder < Formula
  desc "Build the Ayah Quran companion on your Mac from verified source"
  homepage "https://github.com/muqaribfarooq/ayah-quran-companion"
  url "https://github.com/muqaribfarooq/ayah-quran-companion/archive/28a43a4d6d62f6c648e23445ec03797a0aae96b9.tar.gz"
  version "2.3.0"
  sha256 "21dac133fe0eece95c992ef65e260984a474184a5b594015fad588e988d4df00"
  license "MIT"

  depends_on macos: :sonoma
  depends_on "python@3.13"

  def install
    libexec.install Dir["*"]
    (bin/"ayah-build").write <<~SH
      #!/bin/bash
      set -euo pipefail
      if [[ "${1:-}" == "--version" && $# -eq 1 ]]; then
        echo "Ayah source builder 2.3.0"
        exit 0
      fi
      if [[ "${1:-}" == "--help" || "${1:-}" == "-h" || $# -ne 1 || "${1:-}" != "--accept-terms" ]]; then
        cat <<'USAGE'
      Ayah source builder 2.3.0
      Builds a personal, non-commercial local DMG (not a public prebuilt app).
      Requires macOS 14+ and full Xcode, opened once for setup.
      Review https://tanzil.net/docs/Text_License and https://tanzil.net/trans/
      Then run: ayah-build --accept-terms
      Output: Ayah-Mac-Local-Test.dmg in the current directory.
      No existing app is replaced, and no binary is uploaded.
      USAGE
        if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then exit 0; fi
        exit 2
      fi
      if [[ "$(uname -s)" != "Darwin" ]]; then
        echo "Ayah requires macOS and full Xcode." >&2
        exit 2
      fi
      out="$(pwd -P)/Ayah-Mac-Local-Test.dmg"
      if [[ -e "$out" || -L "$out" ]]; then
        echo "The DMG already exists: $out. Move it before rebuilding." >&2
        exit 1
      fi
      if ! xcodebuild -version >/dev/null 2>&1; then
        echo "Install full Xcode, open it once, and select it in Xcode Settings." >&2
        exit 1
      fi
      source_dir=#{libexec.to_s.shellescape}
      export PATH=#{(Formula["python@3.13"].opt_libexec/"bin").to_s.shellescape}:"$PATH"
      work="$(mktemp -d "${TMPDIR:-/tmp}/ayah-homebrew.XXXXXXXX")"
      trap 'rm -rf "$work"' EXIT
      mkdir "$work/source"
      cp -R "$source_dir/." "$work/source/"
      chmod -R u+w "$work/source"
      (
        cd "$work/source"
        /bin/bash Scripts/build_mac_dmg.sh --accept-terms
      )
      built="$work/source/dist/Ayah-Mac-Local-Test.dmg"
      test -f "$built"
      # Do not replace a file that appeared while Xcode was building.
      mv -n "$built" "$out"
      if [[ -e "$built" ]]; then
        echo "The destination appeared during the build; it was not overwritten." >&2
        exit 1
      fi
      echo "Local DMG ready: $out"
      echo "Open the DMG and drag Ayah into Applications."
    SH
    chmod 0755, bin/"ayah-build"
  end

  def caveats
    <<~EOS
      This source builder does not install a compiled app.
      Make sure full Xcode is installed and initialized.
      Review the non-commercial Quran data terms:
        https://tanzil.net/docs/Text_License
        https://tanzil.net/trans/
      Then run:
        ayah-build --accept-terms
        open Ayah-Mac-Local-Test.dmg
      The DMG is a local development build, not a notarized public release.
    EOS
  end

  test do
    assert_match "Ayah source builder 2.3.0", shell_output("#{bin}/ayah-build --version")
    assert_match "Review", shell_output("#{bin}/ayah-build --help")
    assert_match "Review", shell_output("#{bin}/ayah-build", 2)
  end
end
