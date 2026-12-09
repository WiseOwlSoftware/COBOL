#!/usr/bin/env python3
"""capture_oracle.py — capture the architecture review's behavior-neutrality oracle (kb/Work PB2116;
docs/rearchitecture/DESIGN-architecture-review.md §4 items 1 and 2).

For every compile the file-driven suites perform — the conformance corpus (positive goldens at their edition, every
negative fixture at each edition its `*> reject-at:` header names), the NIST CCVS golden run and its INV-1 continuity
cells, and the version-matrix construct samples at every edition and severity axis their theories compile — it
captures the emitted C# and the diagnostic stream (outcome, compile-time output, every error and warning with its
code, severity, line, column and message). The population and the compiles are the SUITES' OWN: they live in
`tests/WiseOwl.Cobol.Tests.Conformance/ArchOracle.cs`, enumerated from the same row sources and compiled through the same
option builders the theories call, and `ArchOracleDriftTests` holds every row source enrolled. This script only builds
and runs `tests/WiseOwl.Cobol.ArchOracle` (the process that hosts that code outside xunit) and writes the manifest.

THE PARSE KIND (--parse; kb/Work PB2350; DESIGN-architecture-review.md §4.2, §4 item 3). The same population and the
same compiles, observed instead at the front end's one preparation of every reading (CobolTokenStream, through
IReadingObserver): each case's token streams (type, channel, offsets, line, column, text, the last lexer's errors and its
final mode) and the shape of every parse tree its compile built. The oracle of every grammar and lexer wave. Its capture
is TestResults/arch-oracle-parse/<label>/, each case's `<id>.tokens.txt.gz` and `<id>.trees.txt.gz` (gzipped: the NIST
programs' streams are large) and a manifest whose pair is [SHA-256 of the tokens text, SHA-256 of the trees text].

OUTPUT
  TestResults/arch-oracle/<label>/            every case's `<id>.g.cs` and `<id>.diag.txt` (gitignored; diff locally)
  TestResults/arch-oracle/<label>/manifest.json   one line per case: id -> [SHA-256 of the C# or null, SHA-256 of the
                                              diagnostics, TreeHash or null, RoslynIlHash or null]; <label> is the
                                              commit's first 12 hex digits, `-dirty` appended when the work tree has
                                              changes. TreeHash is the SHA-256 of the emit tree's canonical dump
                                              (`EmitTreeDump`), RoslynIlHash that of the decoded IL and metadata of the
                                              assembly the same compile wrote, without its PDB and MVID (kb/Work PB6856);
                                              both come from the ONE compile, none is made twice

NOTHING IS COMMITTED (kb/Work PB3107). A capture is a pure function of its commit (DETERMINISM, below), so the baseline a
change is compared against is the capture of that change's own BASE commit, which scripts/arch/compare_oracle.py makes
on demand. A committed baseline could describe only the tree it was recorded on, and GitHub's merge queue lands a pull
request on a tree no branch ever recorded (its group is built on every group ahead of it), so every committed baseline
was stale or doubled in the queue whenever two input-changing landings were queued together.

DETERMINISM. The same commit captures the same manifest run after run, and on Windows and on Linux (a COPY text is
named by the file's own directory-entry spelling on either, CompilationInputs.LocateFile). The C# side writes the repository
root and each scratch directory as `<repo>` / `<scratch>` with forward slashes, normalizes line endings, and masks the
WHEN-COMPILED stamp of a compilation that recorded reading the compile clock; this side scrubs every COBOL* variable
from the environment (a NIST edition override or a directive's environment read would otherwise reach the output),
switches the compiled-program cache OFF (the oracle observes the compiler, never a stored result), and runs from the
repository root (the default COBOL library searches the working directory).

USAGE
  python scripts/arch/capture_oracle.py [--parse] [--no-build] [--jobs N]
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path
sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import toolchain  # noqa: E402  — THE target framework, read from Directory.Build.props (kb/Work PB5971, PB6951)

REPO = Path(__file__).resolve().parents[2]
HOST_PROJECT = REPO / "tests" / "WiseOwl.Cobol.ArchOracle" / "WiseOwl.Cobol.ArchOracle.csproj"
RESULTS = REPO / "TestResults" / "arch-oracle"
SCHEMA = 1

#: The fields of one `cases.tsv` line per kind: id, population, then the kind's observations (emit: C#, diagnostics, TreeHash,
#: RoslynIlHash, the comma-separated families of the tree's nodes; parse: tokens, trees).
ROW_FIELDS = {"emit": 7, "parse": 4}

#: The two observations of one population: kind -> (the captures' root, the host's verb). A manifest written before the
#: parse kind existed names no kind, and is an emit capture.
KINDS = {
    "emit": (RESULTS, "capture"),
    "parse": (REPO / "TestResults" / "arch-oracle-parse", "parse"),
}


def git(*args: str) -> str:
    return subprocess.run(["git", "-C", str(REPO), *args], check=True, capture_output=True, text=True).stdout


def commit_state() -> tuple[str, bool]:
    """HEAD's sha and whether the work tree differs from it (tracked changes or untracked files) anywhere but
    `.claude/`, the agent harness's own settings, which no compile reads."""
    return (git("rev-parse", "HEAD").strip(),
            git("status", "--porcelain", "--", ".", ":(exclude).claude").strip() != "")


def host_dll(configuration: str) -> Path:
    """The built host at this tree's one target framework (never a glob over `bin/<configuration>/*`: kb/Work PB6951)."""
    dll = HOST_PROJECT.parent / "bin" / configuration / toolchain.target_framework(REPO / "Directory.Build.props") / "WiseOwl.Cobol.ArchOracle.dll"
    if not dll.is_file():
        sys.exit(f"capture_oracle: expected a built WiseOwl.Cobol.ArchOracle.dll at {dll}, found none "
                 f"(build it, or drop --no-build)")
    return dll


def oracle_environment() -> dict[str, str]:
    env = {k: v for k, v in os.environ.items() if not k.upper().startswith("COBOL")}
    env["WISEOWL_COBOL_COMPILE_CACHE"] = "off"
    return env


def write_manifest(path: Path, commit: str, dirty: bool, rows: list[list[str]], kind: str = "emit") -> None:
    """One case per line, ordinal id order, so two manifests diff line by line."""
    population: dict[str, int] = {}
    for _, pop, *_ in rows:
        population[pop] = population.get(pop, 0) + 1
    lines = ["{",
             f'  "schema": {SCHEMA},',
             f'  "kind": {json.dumps(kind)},',
             f'  "commit": {json.dumps(commit)},',
             f'  "dirty": {json.dumps(dirty)},',
             f'  "cases_total": {len(rows)},',
             '  "population": {' + ", ".join(f"{json.dumps(k)}: {v}" for k, v in sorted(population.items())) + "},",
             '  "cases": {']
    for i, (case_id, _, csharp, diagnostics, *hashes) in enumerate(rows):
        cs = "null" if csharp == "-" else json.dumps(csharp)
        rest = "".join(", " + ("null" if h == "-" else json.dumps(h)) for h in hashes)
        lines.append(f"    {json.dumps(case_id)}: [{cs}, {json.dumps(diagnostics)}{rest}]" + ("," if i < len(rows) - 1 else ""))
    lines += ["  }", "}", ""]
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes("\n".join(lines).encode("utf-8"))


def capture(*, build: bool = True, jobs: int | None = None, configuration: str = "Debug", kind: str = "emit") -> Path:
    """Capture HEAD (plus any work-tree changes) as `kind`; returns the manifest path under the kind's root
    (TestResults/arch-oracle/ or TestResults/arch-oracle-parse/)."""
    root, verb = KINDS[kind]
    commit, dirty = commit_state()
    label = commit[:12] + ("-dirty" if dirty else "")
    out = root / label
    if build:
        r = subprocess.run(["dotnet", "build", str(HOST_PROJECT), "-c", configuration, "-nologo", "-v", "quiet"],
                           cwd=REPO)
        if r.returncode != 0:
            sys.exit(f"capture_oracle: building {HOST_PROJECT.relative_to(REPO)} failed (exit {r.returncode})")
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    command = ["dotnet", str(host_dll(configuration)), verb, "--out", str(out)]
    if jobs:
        command += ["--jobs", str(jobs)]
    started = time.monotonic()
    r = subprocess.run(command, cwd=REPO, env=oracle_environment())
    elapsed = time.monotonic() - started
    if r.returncode != 0:
        sys.exit(f"capture_oracle: the capture failed (exit {r.returncode}); no manifest was written")
    rows = [line.split("\t") for line in (out / "cases.tsv").read_text(encoding="utf-8").splitlines() if line]
    if any(len(row) != ROW_FIELDS[kind] for row in rows):
        sys.exit("capture_oracle: cases.tsv has a malformed line")
    manifest = out / "manifest.json"
    write_manifest(manifest, commit, dirty, rows, kind)
    print(f"capture_oracle: {len(rows)} cases of {label} in {elapsed:.0f} s -> {manifest.relative_to(REPO).as_posix()}")
    return manifest


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--parse", action="store_true",
                        help="capture the token streams and parse-tree shapes instead (the grammar waves' oracle)")
    parser.add_argument("--no-build", action="store_true", help="run the already-built host")
    parser.add_argument("--jobs", type=int, help="parallel compiles (default: the processor count)")
    args = parser.parse_args()
    capture(build=not args.no_build, jobs=args.jobs, kind="parse" if args.parse else "emit")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
