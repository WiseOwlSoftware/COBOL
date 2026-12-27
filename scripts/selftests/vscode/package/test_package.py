#!/usr/bin/env python3
"""Cases of package.py: the extension's version rises with every version of the compiler, and only a preview is marked as one.
Run: PYTHONPATH=scripts python scripts/selftests/vscode/package/test_package.py"""
from __future__ import annotations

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


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
