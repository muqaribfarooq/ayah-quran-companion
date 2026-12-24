#!/usr/bin/env python3
"""Portable wrapper tests; no Xcode, Quran downloads or real installs are run."""
from pathlib import Path
import os
import re
import shlex
import subprocess
import tempfile
import textwrap

root = Path(__file__).resolve().parents[1]
formula = (root / "Formula/ayah-builder.rb").read_text()
wrapper = textwrap.dedent(re.search(r"\.write <<~SH\n(.*?)\n    SH", formula, re.S)[1]) + "\n"

with tempfile.TemporaryDirectory(prefix="ayah-wrapper-test-") as tmp:
    root_tmp = Path(tmp)
    source = root_tmp / "source with spaces"
    scripts = source / "Scripts"
    scripts.mkdir(parents=True)
    # Stub the independently tested Xcode/DMG builder. The real one is not run here.
    (scripts / "build_mac_dmg.sh").write_text(
        '#!/bin/bash\nset -eu\n[[ "$*" == "--accept-terms" ]]\n'
        '[[ "${AYAH_TEST_FAIL:-0}" == 0 ]] || exit 7\n'
        'mkdir dist\nprintf "test-only" > dist/Ayah-Mac-Local-Test.dmg\n'
    )
    fake_bin = root_tmp / "fake-bin"
    fake_bin.mkdir()
    for name, body in (("uname", 'echo Darwin'), ("xcodebuild", 'echo "Mock Xcode"')):
        f = fake_bin / name
        f.write_text("#!/bin/bash\n" + body + "\n")
        f.chmod(0o755)
    rendered = wrapper.replace("#{libexec.to_s.shellescape}", shlex.quote(str(source)))
    rendered = rendered.replace('#{(Formula["python@3.13"].opt_libexec/"bin").to_s.shellescape}',
                                shlex.quote(str(fake_bin)))
    assert "#{" not in rendered
    helper = root_tmp / "ayah-build"
    helper.write_text(rendered)
    helper.chmod(0o755)
    subprocess.run(["bash", "-n", str(helper)], check=True)

    cwd = root_tmp / "output with spaces"
    cwd.mkdir()
    output = cwd / "Ayah-Mac-Local-Test.dmg"
    env = dict(os.environ, PATH=str(fake_bin) + ":" + os.environ["PATH"], TMPDIR=tmp)
    def run(*args, extra=None):
        return subprocess.run([str(helper), *args], cwd=cwd,
                              env=env | (extra or {}), capture_output=True, text=True)
    assert run("--version").stdout.strip() == "Ayah source builder 2.3.0"
    assert "Review" in run("--help").stdout
    assert run().returncode == 2 and not output.exists()
    assert run("--unknown").returncode == 2 and not output.exists()
    failure = run("--accept-terms", extra={"AYAH_TEST_FAIL": "1"})
    assert failure.returncode == 7 and not output.exists()
    result = run("--accept-terms")
    assert result.returncode == 0, result.stderr
    assert output.read_text() == "test-only"
    assert not (source / "dist").exists()
    output.write_text("keep existing file")
    assert run("--accept-terms").returncode != 0
    assert output.read_text() == "keep existing file"
    output.unlink()
    output.symlink_to(cwd / "missing")
    assert run("--accept-terms").returncode != 0
    assert output.is_symlink() and not (cwd / "missing").exists()
    assert not list(root_tmp.glob("ayah-homebrew.*"))
print("PASS: help, terms gate, mock build, failure, paths, cleanup, and no-overwrite.")
