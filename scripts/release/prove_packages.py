#!/usr/bin/env python3
"""prove_packages.py — the packages of a release, installed and used as a user does (DESIGN-USER-DOCUMENTATION.md section 6).

    python scripts/release/prove_packages.py --packages DIR [--keep]

DIR holds the packages of one version (`python scripts/release/pack.py`). In a directory of its own, on the platform it runs
on, this

  * holds DIR to the release's packages, each once and all at one version;
  * installs the tool WiseOwl.COBOL from DIR and requires `cobol --version` to print that version;
  * compiles and runs proof/ledger.cob, which writes and reads a file, calls proof/addtax.cob, compiled apart from it, and
    writes a report, and compares its output and the report with what the standard requires;
  * does the same with the portable compiler of WiseOwl.COBOL.any, which the platforms without a package of their own install;
  * builds and runs proof/consumer/, a C# program that references the package WiseOwl.COBOL.Runtime and calls ADDTAX.

Nothing of the user's is read or written: the tool goes into a tool path, the only package source is DIR, and the package
cache and the dotnet command's home are directories of the run. They are removed at the end, unless --keep.

Exit status: 0 proven, 1 not (the reason on the last line), 2 a usage error.
"""
from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path
from xml.sax.saxutils import quoteattr

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from standard_streams import ensure_utf8  # noqa: E402

PROOF = HERE / "proof"
TOOL, RUNTIME, PORTABLE = "WiseOwl.COBOL", "WiseOwl.COBOL.Runtime", "WiseOwl.COBOL.any"
#: Every package of a release, in the order they are pushed: the one that names the others last, so nobody meets it before them.
PACKAGES = (RUNTIME, "WiseOwl.COBOL.win-x64", "WiseOwl.COBOL.linux-x64", PORTABLE, TOOL)
OUTPUT = ["PAPER    000108.00", "INK      000270.54", "TAPE     000021.58", "STATUS 10"]
REPORT = ["PAPER        108.00", "INK          270.54", "TAPE          21.58", "TOTAL        400.12"]
_FILE = re.compile(r"(?P<id>[A-Za-z][A-Za-z0-9.-]*?)\.(?P<version>\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?)\.(?P<kind>nupkg|snupkg)")


class NotProven(Exception):
    """A step that did not do what a user of the packages needs."""


def release_version(names: list[str]) -> str:
    """The one version of the packages named `names` (file names); NotProven unless they are exactly a release's: each package of
    PACKAGES once, the runtime's symbols, nothing else, at one version."""
    found, versions = [], set()
    for name in names:
        m = _FILE.fullmatch(name)
        if m is None:
            raise NotProven(f"{name} is no package file")
        found.append((m["id"], m["kind"]))
        versions.add(m["version"])
    want = [(p, "nupkg") for p in PACKAGES] + [(RUNTIME, "snupkg")]
    if sorted(found) != sorted(want):
        raise NotProven(f"the packages are {sorted(found)}, and a release has {sorted(want)}")
    if len(versions) != 1:
        raise NotProven(f"the packages have several versions: {', '.join(sorted(versions))}")
    return versions.pop()


def lines(text: str) -> list[str]:
    """The lines of `text` that hold anything, without the spaces at their ends."""
    return [ln.rstrip() for ln in text.splitlines() if ln.strip()]


class Proof:
    def __init__(self, packages: Path, work: Path):
        self.packages, self.work = packages, work
        dotnet = shutil.which("dotnet")
        if dotnet is None:
            raise NotProven("no dotnet command is on the PATH")
        # A tool's launcher finds the runtime by DOTNET_ROOT where the SDK is not in the platform's own place, as every tool's does.
        self.environment = {"DOTNET_ROOT": str(Path(dotnet).resolve().parent)} | os.environ | {
            "DOTNET_CLI_HOME": str(work / "home"), "NUGET_PACKAGES": str(work / "package-cache"),
            "DOTNET_ADD_GLOBAL_TOOLS_TO_PATH": "0", "DOTNET_GENERATE_ASPNET_CERTIFICATE": "0", "DOTNET_NOLOGO": "1",
            "DOTNET_CLI_TELEMETRY_OPTOUT": "1", "MSBUILDDISABLENODEREUSE": "1", "UseSharedCompilation": "false"}

    def run(self, *command: str | Path, cwd: Path) -> str:
        done = subprocess.run([str(c) for c in command], cwd=cwd, env=self.environment, capture_output=True, text=True,
                              encoding="utf-8", errors="replace", stdin=subprocess.DEVNULL)
        if done.returncode != 0:
            raise NotProven(f"{' '.join(map(str, command))} exited {done.returncode}:\n{done.stdout}{done.stderr}")
        return done.stdout

    def programs(self, name: str, *cobol: str | Path) -> Path:
        """LEDGER and ADDTAX compiled by the command `cobol` and run, in the directory `name`; the directory."""
        at = self.work / name
        at.mkdir()
        for source in ("addtax", "ledger"):
            (at / f"{source}.cob").write_bytes((PROOF / f"{source}.cob").read_bytes())
            self.run(*cobol, f"{source}.cob", "-o", f"{source}.dll", cwd=at)
        output = lines(self.run("dotnet", "ledger.dll", cwd=at))
        report = lines((at / "ledger.rpt").read_text(encoding="utf-8").replace("\f", "\n"))
        if output != OUTPUT:
            raise NotProven(f"{name}: LEDGER displayed {output}, and the standard requires {OUTPUT}")
        if report != REPORT:
            raise NotProven(f"{name}: LEDGER's report is {report}, and the standard requires {REPORT}")
        print(f"  {name}: a file, a CALL and a report compiled and run")
        return at

    def prove(self) -> str:
        version = release_version(sorted(p.name for p in self.packages.iterdir()))
        # The run's own directories stand under this file, so the packages come from DIR alone whatever the user's configuration says.
        (self.work / "nuget.config").write_text(
            f"<configuration><packageSources><clear /><add key=\"release\" value={quoteattr(str(self.packages))} />"
            "</packageSources><packageSourceMapping><clear /></packageSourceMapping></configuration>\n", encoding="utf-8")
        tools = self.work / "tools"
        self.run("dotnet", "tool", "install", TOOL, "--version", version, "--tool-path", tools,
                 "--configfile", self.work / "nuget.config", cwd=self.work)
        cobol = tools / ("cobol.exe" if os.name == "nt" else "cobol")
        said = self.run(cobol, "--version", cwd=self.work).strip()
        if said.split("+")[0] != version:
            raise NotProven(f"cobol --version prints {said}, and the package is {version}")
        print(f"  the tool installs, and cobol --version prints {said}")
        at = self.programs("installed", cobol)

        with zipfile.ZipFile(self.packages / f"{PORTABLE}.{version}.nupkg") as z:
            z.extractall(self.work / "portable-package")
        found = list((self.work / "portable-package").glob("tools/*/any/cobol.dll"))
        if len(found) != 1:
            raise NotProven(f"{PORTABLE} holds {len(found)} compilers")
        self.programs("portable", "dotnet", found[0])

        consumer = self.work / "consumer"
        consumer.mkdir()
        for source in (PROOF / "consumer").iterdir():
            if source.is_file():
                (consumer / source.name).write_bytes(source.read_bytes())
        self.run("dotnet", "build", "-c", "Release", "-o", consumer / "out", f"-p:RuntimeVersion={version}",
                 f"-p:CobolAssembly={at / 'addtax.dll'}", cwd=consumer)
        answer = self.run("dotnet", consumer / "out" / "consumer.dll", cwd=consumer).strip()
        if answer != "108.00":
            raise NotProven(f"the C# program printed {answer!r}, and 100.00 with 8 per cent is 108.00")
        print(f"  a C# program built on {RUNTIME} calls ADDTAX")
        return version


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--packages", type=Path, required=True, metavar="DIR", help="the directory of the release's packages")
    ap.add_argument("--keep", action="store_true", help="keep the run's directory and print it")
    a = ap.parse_args()
    if not a.packages.is_dir():
        ap.error(f"{a.packages} is no directory")
    with tempfile.TemporaryDirectory(prefix="wiseowl-cobol-proof-", delete=not a.keep) as work:
        if a.keep:
            print(f"kept: {work}")
        try:
            version = Proof(a.packages.resolve(), Path(work).resolve()).prove()
        except NotProven as e:
            print(f"=== PACKAGES: NOT PROVEN: {e} ===")
            return 1
    print(f"=== PACKAGES: PROVEN on {sys.platform}, version {version} ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
