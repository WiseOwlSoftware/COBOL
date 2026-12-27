#!/usr/bin/env python3
"""Cases of package.py: the extension's version rises with every version of the compiler, and only a preview is marked as one.
Run: PYTHONPATH=scripts python scripts/selftests/vscode/package/test_package.py"""
from __future__ import annotations

import subprocess
import sys
import zipfile

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

package = selftest_cases.subject(__file__)   # scripts/vscode/package.py


def case_01_the_version_rises_with_the_compilers(expect):
    in_order = ["0.9.0", "1.0.0-preview.1", "1.0.0-preview.2", "1.0.0-preview.998", "1.0.0", "1.0.1-preview.1", "1.0.1", "1.0.2", "1.1.0-preview.1", "2.0.0"]
    versions = [tuple(map(int, package.extension_version(v)[0].split("."))) for v in in_order]
    expect("each is higher than the one before", all(a < b for a, b in zip(versions, versions[1:])), str(versions))
    expect.equal("a preview", package.extension_version("1.0.0-preview.2"), ("1.0.2", True))
    expect.equal("a release", package.extension_version("1.0.0"), ("1.0.999", False))


def case_02_a_version_without_a_place_in_the_order_is_refused(expect):
    for version in ("1.0", "1.0.0-rc.1", "1.0.0-preview", "1.0.0-preview.0", "1.0.0-preview.999"):
        try:
            package.extension_version(version)
        except SystemExit as refused:
            expect(f"{version} is refused by name", version in str(refused))
        else:
            expect(f"{version} is refused", False)


def case_03_the_manifest_marks_a_preview(expect):
    for version, marked in (("1.0.0-preview.1", True), ("1.0.0", False)):
        out = scratch_dir("vsix-") / "e.vsix"
        package.write(out, version)
        with zipfile.ZipFile(out) as z:
            manifest = z.read("extension.vsixmanifest").decode("utf-8")
        expect.equal(f"{version} is marked as a pre-release", "Microsoft.VisualStudio.Code.PreRelease" in manifest, marked)


def case_04_builds_that_write_the_file_together_all_succeed(expect):
    out = scratch_dir("vsix-") / "e.vsix"
    for n in range(12):
        out.unlink(missing_ok=True)
        # Two builds of one version and two of others: a file that is right already and one that is replaced.
        runs = [subprocess.Popen([sys.executable, package.__file__, "--version", f"1.0.0-preview.{v}", "--out", str(out)], stderr=subprocess.PIPE, text=True)
                for v in (1, 1, 2, 3)]
        errors = [run.communicate()[1] for run in runs]
        if any(run.returncode for run in runs):
            expect(f"round {n}: every build succeeds", False, "".join(errors)[-300:])
    expect("the file is a whole package", zipfile.ZipFile(out).testzip() is None)
    expect.equal("and stands alone", [p.name for p in out.parent.iterdir()], ["e.vsix"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
