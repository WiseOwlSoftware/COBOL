"""packages.py — the packages of a release, one entry each, and the license each must carry (DESIGN-USER-DOCUMENTATION.md section 6).

A new package is one more entry of PACKAGES. The proof of the packages (prove_release.py), the check before a publish (may_publish.py)
and the order of the push all read them here.

THE LICENSES ARE THE OWNER'S DECISION (kb/Work PB3159), and this is the one place it is entered: COMPILER's `sha256` is the digest of the
approved text of the file LICENSE, which `python scripts/release/packages.py` prints for the file as it stands. While it is None no
text is approved, and nothing may be published.
"""
from __future__ import annotations

import hashlib
import re
import sys
import zipfile
from dataclasses import dataclass
from pathlib import Path
from xml.etree import ElementTree

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402

LICENSE_FILE = "LICENSE"
#: The digest of the text the owner decided to replace: it is never the approved one.
REPLACED = "e52b01f9eef0325596f195372d33ee5345395d65abd0a0471cc88a7092730b18"


@dataclass(frozen=True)
class License:
    """What a package's nuspec says of its license: an SPDX `expression`, or the file LICENSE whose text has the digest `sha256`."""
    expression: str | None = None
    sha256: str | None = None


COMPILER = License(sha256=None)
RUNTIME = License(expression="Apache-2.0")


@dataclass(frozen=True)
class Package:
    id: str
    license: License
    symbols: bool = False   # a .snupkg stands beside it


#: Every package of a release, in the order they are pushed: a package that names others comes after them, so nobody meets it first.
PACKAGES = (
    Package("WiseOwl.COBOL.Runtime", RUNTIME, symbols=True),
    Package("WiseOwl.COBOL.win-x64", COMPILER),
    Package("WiseOwl.COBOL.linux-x64", COMPILER),
    Package("WiseOwl.COBOL.any", COMPILER),
    Package("WiseOwl.COBOL", COMPILER),
    Package("WiseOwl.COBOL.Sdk", COMPILER),
    Package("WiseOwl.COBOL.Templates", COMPILER),
)


def text_digest(text: bytes) -> str:
    """The digest of a license's text, whatever its line ends."""
    return hashlib.sha256(text.replace(b"\r\n", b"\n")).hexdigest()


def undecided(text: bytes) -> str | None:
    """Why `text`, a file LICENSE, is not the approved license of the compiler; None when it is."""
    if COMPILER.sha256 is None:
        return "no license text is approved (COMPILER in scripts/release/packages.py)"
    if COMPILER.sha256 == REPLACED or text_digest(text) == REPLACED:
        return "it is the text the owner decided to replace"
    return None if text_digest(text) == COMPILER.sha256 else "it is not the approved text"


def nuspec(xml: bytes) -> dict[str, str | None]:
    """The license element's type and text and the repository commit a nuspec states."""
    # the namespace differs with the features a package uses
    root = ElementTree.fromstring(re.sub(rb'\sxmlns="[^"]*"', b"", xml, count=1))
    license_, repository = root.find("metadata/license"), root.find("metadata/repository")
    return {"type": None if license_ is None else license_.get("type"), "license": None if license_ is None else license_.text,
            "commit": None if repository is None else repository.get("commit")}


def wrong_license(package: Package, file: Path) -> str | None:
    """Why the package file `file` does not carry the license decided for `package`; None when it does."""
    with zipfile.ZipFile(file) as z:
        stated = nuspec(z.read(f"{package.id}.nuspec"))
        text = z.read(LICENSE_FILE) if LICENSE_FILE in z.namelist() else None
    if package.license.expression is not None:
        if (stated["type"], stated["license"]) == ("expression", package.license.expression):
            compiler = text is not None and text_digest(text) in (REPLACED, COMPILER.sha256)
            return "it holds the compiler's license as its LICENSE" if compiler else None
        return f"its license is {stated['type']} {stated['license']}, not the expression {package.license.expression}"
    if (stated["type"], stated["license"]) != ("file", LICENSE_FILE) or text is None:
        return f"its license is {stated['type']} {stated['license']}, not the file {LICENSE_FILE}"
    return undecided(text)


if __name__ == "__main__":
    ensure_utf8()
    print(text_digest((REPO / LICENSE_FILE).read_bytes()))
