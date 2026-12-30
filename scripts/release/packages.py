"""packages.py — the packages of a release, one entry each, and the license they carry (DESIGN-USER-DOCUMENTATION.md section 6).

A new package is one more entry of PACKAGES. The proof of the packages (prove_release.py), the check before a publish (may_publish.py)
and the order of the push all read them here.

THE LICENSE IS THE OWNER'S DECISION (kb/Work PB3159): every package is under the Apache License 2.0, stated as the SPDX expression
EXPRESSION, and carries the file LICENSE, whose text has the digest TEXT (`python scripts/release/packages.py` prints the digest of the
file as it stands).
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
EXPRESSION = "Apache-2.0"
#: The digest of the Apache License 2.0 as the Apache Software Foundation publishes it.
TEXT = "cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30"


@dataclass(frozen=True)
class Package:
    id: str
    symbols: bool = False   # a .snupkg stands beside it


#: Every package of a release, in the order they are pushed: a package that names others comes after them, so nobody meets it first.
PACKAGES = (
    Package("WiseOwl.COBOL.Runtime", symbols=True),
    Package("WiseOwl.COBOL.win-x64"),
    Package("WiseOwl.COBOL.linux-x64"),
    Package("WiseOwl.COBOL.any"),
    Package("WiseOwl.COBOL"),
    Package("WiseOwl.COBOL.Sdk"),
    Package("WiseOwl.COBOL.Templates"),
)


def text_digest(text: bytes) -> str:
    """The digest of a license's text, whatever its line ends."""
    return hashlib.sha256(text.replace(b"\r\n", b"\n")).hexdigest()


def wrong_text(text: bytes) -> str | None:
    """Why `text`, a file LICENSE, is not the license; None when it is."""
    return None if text_digest(text) == TEXT else "it is not the text of the Apache License 2.0"


def nuspec(xml: bytes) -> dict[str, str | None]:
    """The license element's type and text and the repository commit a nuspec states."""
    # the namespace differs with the features a package uses
    root = ElementTree.fromstring(re.sub(rb'\sxmlns="[^"]*"', b"", xml, count=1))
    license_, repository = root.find("metadata/license"), root.find("metadata/repository")
    return {"type": None if license_ is None else license_.get("type"), "license": None if license_ is None else license_.text,
            "commit": None if repository is None else repository.get("commit")}


def wrong_license(package: Package, file: Path) -> str | None:
    """Why the package file `file` does not carry the license; None when it does."""
    with zipfile.ZipFile(file) as z:
        stated = nuspec(z.read(f"{package.id}.nuspec"))
        text = z.read(LICENSE_FILE) if LICENSE_FILE in z.namelist() else None
    if (stated["type"], stated["license"]) != ("expression", EXPRESSION):
        return f"its license is {stated['type']} {stated['license']}, not the expression {EXPRESSION}"
    if text is None:
        return f"it holds no {LICENSE_FILE}"
    return None if (reason := wrong_text(text)) is None else f"its {LICENSE_FILE}: {reason}"


if __name__ == "__main__":
    ensure_utf8()
    print(text_digest((REPO / LICENSE_FILE).read_bytes()))
