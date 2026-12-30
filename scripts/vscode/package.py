#!/usr/bin/env python3
"""package.py — THE EXTENSION AS A .vsix, the package file VS Code installs (editors/vscode/).

    python scripts/vscode/package.py --version 1.0.0-preview.1 --out FILE.vsix

A .vsix is a zip file: the extension's files under `extension/`, a manifest `extension.vsixmanifest` that repeats what
package.json says, and `[Content_Types].xml`, the parts `vsce package` writes. The build of src/WiseOwl.Cobol.Cli runs this
script, so the compiler's package holds the extension of its own version and neither the build nor a user needs Node.

`--version` is the compiler's version. An extension's is three plain numbers and the Marketplace takes each once, so its last
number holds the patch and the preview (`extension_version`). The same sources give the same bytes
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
import time
import zipfile
from pathlib import Path
from typing import Any
from xml.sax.saxutils import escape, quoteattr

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
SOURCE = REPO / "editors" / "vscode"
#: The files of the extension, by their path in it. A file of SOURCE this list lacks is refused, not left out.
FILES = {
    "package.json": SOURCE / "package.json",
    "README.md": SOURCE / "README.md",
    "LICENSE.txt": REPO / "LICENSE",
    "icon.png": REPO / "assets" / "icon.png",
    "language-configuration.json": SOURCE / "language-configuration.json",
    "syntaxes/cobol.tmLanguage.json": SOURCE / "syntaxes" / "cobol.tmLanguage.json",
}
#: The first time a zip entry can state.
TIME = (1980, 1, 1, 0, 0, 0)

CONTENT_TYPES = """<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension=".json" ContentType="application/json"/>\
<Default Extension=".md" ContentType="text/markdown"/><Default Extension=".png" ContentType="image/png"/><Default Extension=".txt" ContentType="text/plain"/>\
<Default Extension=".vsixmanifest" ContentType="text/xml"/></Types>
"""


def extension_version(product: str) -> tuple[str, bool]:
    """The version of the extension that comes with the compiler of version `product`, and whether that is a preview. Major and minor are
    the compiler's and the last number is its patch times 1000 plus the number of the preview, or plus 999 for the release, so it
    rises with every version of the compiler: 1.0.0-preview.2 has 1.0.2, 1.0.0 has 1.0.999, 1.0.1-preview.1 has 1.0.1001."""
    parts = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)(?:-preview\.(\d+))?", product)
    if parts is None or parts[4] is not None and not 0 < int(parts[4]) < 999:
        raise SystemExit(f"package.py: a version is x.y.z or x.y.z-preview.n, n from 1 to 998, and {product!r} is not")
    return f"{parts[1]}.{parts[2]}.{int(parts[3]) * 1000 + int(parts[4] or 999)}", parts[4] is not None


def manifest(package: dict[str, Any], preview: bool) -> str:
    source = package["repository"]["url"]
    tags = ",".join([*package["keywords"], *(f"__ext_{e.removeprefix('.')}" for lang in package["contributes"]["languages"] for e in lang["extensions"])])
    properties = {
        "Microsoft.VisualStudio.Code.Engine": package["engines"]["vscode"],
        "Microsoft.VisualStudio.Code.ExtensionDependencies": "",
        "Microsoft.VisualStudio.Code.ExtensionPack": "",
        "Microsoft.VisualStudio.Code.ExtensionKind": "ui,workspace,web",
        "Microsoft.VisualStudio.Code.LocalizedLanguages": "",
        # What `vsce publish --pre-release` writes: the Marketplace offers the version to those who ask for pre-releases.
        **({"Microsoft.VisualStudio.Code.PreRelease": "true"} if preview else {}),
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
    <Icon>extension/{package['icon']}</Icon>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code"/>
  </Installation>
  <Dependencies/>
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Content.Details" Path="extension/README.md" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Content.License" Path="extension/LICENSE.txt" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Icons.Default" Path="extension/{package['icon']}" Addressable="true" />
  </Assets>
</PackageManifest>
"""


def write(out: Path, product: str) -> None:
    version, preview = extension_version(product)
    unlisted = {p for p in SOURCE.rglob("*") if p.is_file()} - set(FILES.values())
    if unlisted:
        raise SystemExit(f"package.py: FILES does not list {', '.join(sorted(p.relative_to(SOURCE).as_posix() for p in unlisted))}")
    package = json.loads(FILES["package.json"].read_text(encoding="utf-8"))
    package["version"] = version
    entries = {"extension.vsixmanifest": manifest(package, preview).encode("utf-8"), "[Content_Types].xml": CONTENT_TYPES.encode("utf-8")}
    for name, path in FILES.items():
        entries[f"extension/{name}"] = path.read_bytes()
    entries["extension/package.json"] = (json.dumps(package, indent=2, ensure_ascii=False) + "\n").encode("utf-8")

    packed = io.BytesIO()
    with zipfile.ZipFile(packed, "w", compression=zipfile.ZIP_STORED) as z:
        for name, data in entries.items():
            info = zipfile.ZipInfo(name, date_time=TIME)
            info.create_system = 3   # the platform the script runs on otherwise
            info.external_attr = 0o100644 << 16
            z.writestr(info, data)
    put(out, packed.getvalue())


def put(out: Path, data: bytes) -> None:
    """Make `out` hold `data`, whole at every moment. The builds of several platforms run side by side and each asks for the file:
    one that is right already is only touched. Windows refuses to replace a file that another build replaces or copies just then,
    so a refusal is asked again, for ten seconds in all."""
    out.parent.mkdir(parents=True, exist_ok=True)
    whole = out.with_name(f"{out.name}.{os.getpid()}")
    try:
        for wait in (*(0.01 * 2 ** n for n in range(10)), None):
            try:
                if out.is_file() and out.read_bytes() == data:
                    os.utime(out)
                    return
                whole.write_bytes(data)
                os.replace(whole, out)
                return
            except PermissionError:
                if wait is None:
                    raise
                time.sleep(wait)
    finally:
        whole.unlink(missing_ok=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--version", required=True, help="the compiler's version")
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    write(args.out, args.version)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
