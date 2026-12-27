#!/usr/bin/env python3
"""package.py — THE EXTENSION AS A .vsix, the package file VS Code installs (editors/vscode/).

    python scripts/vscode/package.py --version 1.0.0 --out FILE.vsix

A .vsix is a zip file: the extension's files under `extension/`, a manifest `extension.vsixmanifest` that repeats what
package.json says, and `[Content_Types].xml`, the parts `vsce package` writes. The build of src/WiseOwl.Cobol.Cli runs this
script, so the compiler's package holds the extension of its own version and neither the build nor a user needs Node.

The version is the compiler's without its suffix: an extension's version is three numbers. The same sources give the same bytes
on every platform: the entries stand in a fixed order with one fixed time and are stored, since two builds of zlib may compress
the same text to different bytes.
"""
from __future__ import annotations

import argparse
import io
import json
import os
import re
import sys
import zipfile
from pathlib import Path
from typing import Any
from xml.sax.saxutils import escape, quoteattr

REPO = Path(__file__).resolve().parents[2]
SOURCE = REPO / "editors" / "vscode"
#: The files of the extension, by their path in it. A file of SOURCE this list lacks is refused, not left out.
FILES = {
    "package.json": SOURCE / "package.json",
    "README.md": SOURCE / "README.md",
    "LICENSE.txt": REPO / "LICENSE",
    "language-configuration.json": SOURCE / "language-configuration.json",
    "syntaxes/cobol.tmLanguage.json": SOURCE / "syntaxes" / "cobol.tmLanguage.json",
}
#: The first time a zip entry can state.
TIME = (1980, 1, 1, 0, 0, 0)

CONTENT_TYPES = """<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension=".json" ContentType="application/json"/>\
<Default Extension=".md" ContentType="text/markdown"/><Default Extension=".txt" ContentType="text/plain"/>\
<Default Extension=".vsixmanifest" ContentType="text/xml"/></Types>
"""


def manifest(package: dict[str, Any]) -> str:
    source = package["repository"]["url"]
    tags = ",".join([*package["keywords"], *(f"__ext_{e.removeprefix('.')}" for lang in package["contributes"]["languages"] for e in lang["extensions"])])
    properties = {
        "Microsoft.VisualStudio.Code.Engine": package["engines"]["vscode"],
        "Microsoft.VisualStudio.Code.ExtensionDependencies": "",
        "Microsoft.VisualStudio.Code.ExtensionPack": "",
        "Microsoft.VisualStudio.Code.ExtensionKind": "ui,workspace,web",
        "Microsoft.VisualStudio.Code.LocalizedLanguages": "",
        "Microsoft.VisualStudio.Services.Links.Source": source,
        "Microsoft.VisualStudio.Services.Links.Learn": package["homepage"],
        "Microsoft.VisualStudio.Services.GitHubFlavoredMarkdown": "true",
    }
    listed = "\n".join(f"      <Property Id={quoteattr(k)} Value={quoteattr(v)} />" for k, v in properties.items())
    return f"""<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">
  <Metadata>
    <Identity Language="en-US" Id={quoteattr(package['name'])} Version={quoteattr(package['version'])} Publisher={quoteattr(package['publisher'])} />
    <DisplayName>{escape(package['displayName'])}</DisplayName>
    <Description xml:space="preserve">{escape(package['description'])}</Description>
    <Tags>{escape(tags)}</Tags>
    <Categories>{escape(','.join(package['categories']))}</Categories>
    <GalleryFlags>Public</GalleryFlags>
    <Properties>
{listed}
    </Properties>
    <License>extension/LICENSE.txt</License>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code"/>
  </Installation>
  <Dependencies/>
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Content.Details" Path="extension/README.md" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Content.License" Path="extension/LICENSE.txt" Addressable="true" />
  </Assets>
</PackageManifest>
"""


def write(out: Path, version: str) -> None:
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise SystemExit(f"package.py: the version of an extension is three numbers, and {version!r} is not")
    unlisted = {p for p in SOURCE.rglob("*") if p.is_file()} - set(FILES.values())
    if unlisted:
        raise SystemExit(f"package.py: FILES does not list {', '.join(sorted(p.relative_to(SOURCE).as_posix() for p in unlisted))}")
    package = json.loads(FILES["package.json"].read_text(encoding="utf-8"))
    package["version"] = version
    entries = {"extension.vsixmanifest": manifest(package), "[Content_Types].xml": CONTENT_TYPES}
    for name, path in FILES.items():
        entries[f"extension/{name}"] = path.read_text(encoding="utf-8")
    entries["extension/package.json"] = json.dumps(package, indent=2, ensure_ascii=False) + "\n"

    packed = io.BytesIO()
    with zipfile.ZipFile(packed, "w", compression=zipfile.ZIP_STORED) as z:
        for name, text in entries.items():
            info = zipfile.ZipInfo(name, date_time=TIME)
            info.create_system = 3   # the platform the script runs on otherwise
            info.external_attr = 0o100644 << 16
            z.writestr(info, text.encode("utf-8"))
    # The builds of several platforms run side by side and each asks for the file: one that is right already is only touched.
    out.parent.mkdir(parents=True, exist_ok=True)
    if out.is_file() and out.read_bytes() == packed.getvalue():
        os.utime(out)
        return
    whole = out.with_name(f"{out.name}.{os.getpid()}")
    whole.write_bytes(packed.getvalue())
    os.replace(whole, out)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--version", required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    write(args.out, args.version)
    return 0


if __name__ == "__main__":
    sys.exit(main())
