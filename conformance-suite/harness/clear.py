#!/usr/bin/env python3
"""clear.py — STAGE 2's CLEARING TOOL, one mechanism for every edition: drop `portable: unverified` from the tests an
edition accepts and restore every test the evidence does not carry (DESIGN-conformance-suite.md §8 Stage 2; kb/Work
PB6562, PB6046).

    python conformance-suite/harness/clear.py --edition <85|2002|...> [--report DIR] [--from FILE] [<case folder name> ...]
        run at the repository root; a folder name is a directory of conformance-suite/cases, e.g.
        `VI.6.18@1985-INSPECT-STATEMENT`; with no folder named, every folder of conformance-suite/cases;
        FILE names tests, one path a line (as rewrite.py's --from): only those are candidates, for a pass whose reading of
        the edition's text covers some tests of a folder and not all of them

A test is CLEARED at an edition when (a) its portability lint passes (§3.3), (b) WiseOwl passes it there (a failure
record withdraws it at that edition, `Case.cleared_at`), (c) its expected output is the one the edition's text gives
its rule and (d) its second compiler's verdict is recorded at every edition it accepts whose population holds it, a
failure adjudicated as the compiler's against that edition's text (`measurements.clearing_holds`): a PASS of a second,
independent compiler corroborates (c), and a failure whose cause is unclassified, a non-portable test or an expectation
defect contradicts or leaves open what (c) needs. The tool applies (d) and (a) to the marked tests the edition accepts:
a test (d) holds back keeps its mark with the record's reason; from every other one the mark is removed,
`generate.py --check` (the one reader of the headers and the one portability lint, §10) is run, and every test it
REFUSES is put back as it was, with the lint's own reason, until the check is GREEN. A cleared test that declares a file
owes a status reading (§3.3, critical_status.py), a measurement of its cleared text: when the check says one is owed the
tool records it (`status_reads.py --record`, on this tree's built compiler) and checks again. A refusal inside a library text
(`.cpy`) restores each test of that folder that names the text. It adds no judgement: a test held back stays
unverified, and its reason is the residue's cause (`rewrite.py` reaches the numeric DISPLAY refusals; a second-compiler
failure is adjudicated in its record; the rest is bucketed one note per cause).

OUTPUT: the count line, and with `--report DIR` two files there: `cleared.txt` (one repository-relative path a line) and
`refused.txt` (path, a tab, the reason: the lint's, or the second compiler's record). An input it cannot resolve (a
refusal it cannot place on a test it cleared) fails loudly: every file is put back as it was, the status readings of the run
included, the exit status is 1, and the report is written all the same, with no test cleared and the refusal that stopped the
run as the reason of each test the lint itself did not refuse.
"""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path
from typing import Any, Callable, Iterable

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

MARK = re.compile(r"^(      )?\*> portable: unverified\r?\n", re.M)
REFUSED = re.compile(r"REFUSED\s+(\S+?):(\d+): (.*)")
#: A refusal that says an edition's status reading (critical_status.py, §3.3) is owed: a cleared test that declares a file has
#: none at the edition, or an entry is for a test a restore has just made unverified again. The reading is a measurement of the
#: cleared text (its digest covers the source), so it is made inside the loop, after the marks change, never before.
STATUS_OWED = re.compile(r"has no current status reading at (\S+) \(|no status reading of the (\S+) suite")
STATUS_RECORD = re.compile(r"^wiseowl/status-reads/([^/]+)")
UNASSIGNED = "_unassigned"   # generate.UNASSIGNED: a test of no clause joins no suite, so clearing it changes nothing


#: What the check says of a test the second compiler's complete record lacks (measurements.py).
NO_VERDICT = "no recorded verdict"


def candidates(cases: Iterable[Any], edition: str, folders: list[str] | None = None) -> list[Any]:
    """The marked tests of `cases/` (generate.py's Case) accepted at `edition`, of `folders` when named, in path order."""
    return sorted((c for c in cases
                   if c.tree == "cases" and not c.portable and edition in c.accept and c.folder != UNASSIGNED
                   and (folders is None or c.folder in folders)), key=lambda c: Path(c.path).as_posix())


def strip_mark(text: str) -> str:
    return MARK.sub("", text, count=1)


CASE_ID = re.compile(r"^\s*\*> id: (\S+)", re.M)
POSITION = re.compile(r"\((\d+),(\d+)\)")


def sidecar_after_strip(text: str, sidecar: str) -> str | None:
    """The test's diagnostics sidecar (wiseowl/diagnostics/<id>.json) with every `(line,col)` position past the mark moved
    up one line, because stripping the mark removes a line above the source the position names; None when the mark is
    absent or no position moves. The positions are those of the compiler's diagnostics, so the sidecar's line follows the
    source's."""
    m = MARK.search(text)
    if m is None:
        return None
    mark_line = text.count("\n", 0, m.start()) + 1
    moved = POSITION.sub(lambda p: f"({int(p.group(1)) - 1},{p.group(2)})" if int(p.group(1)) > mark_line else p.group(0),
                         sidecar)
    return None if moved == sidecar else moved


def refusals(output: str) -> list[tuple[str, int, str]]:
    """Every `REFUSED <path>:<line>: <reason>` line of one `generate.py --check` run, its path relative to the suite."""
    return [(path.removeprefix("conformance-suite/"), int(n), why)
            for path, n, why in REFUSED.findall(output.replace("\\", "/"))]


def status_owed(found: list[tuple[str, int, str]]) -> set[str]:
    """The editions whose status reading the refusals say is owed (`STATUS_OWED`, `STATUS_RECORD`)."""
    out = set()
    for path, _line, why in found:
        if m := STATUS_OWED.search(why):
            out.add(m.group(1) or m.group(2))
        elif m := STATUS_RECORD.match(path):
            out.add(m.group(1))
    return out


class Stopped(RuntimeError):
    """The run met a refusal it cannot place and put every file back; `reasons` says of each test why it is not cleared."""

    def __init__(self, message: str, reasons: dict[Path, str]) -> None:
        super().__init__(message)
        self.reasons = reasons


class _Kept:
    """The bytes of files a run is about to change, and their return to the tree."""

    def __init__(self) -> None:
        self._files: dict[Path, bytes] = {}
        self._folders: dict[Path, set[Path]] = {}

    def file(self, path: Path) -> bytes:
        if path not in self._files:
            self._files[path] = path.read_bytes()
        return self._files[path]

    def folder(self, path: Path) -> None:
        """Keep every file below `path`, and that no other one stands there."""
        if path not in self._folders:
            self._folders[path] = {f for f in path.rglob("*") if f.is_file()}
            for f in self._folders[path]:
                self.file(f)

    def restore(self) -> None:
        for path, present in self._folders.items():
            for f in [f for f in path.rglob("*") if f.is_file() and f not in present]:
                f.unlink()
        for f, content in self._files.items():
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_bytes(content)


def clear(files: list[Path], suite: Path, check: Callable[[], str],
          measure: Callable[[str], None] | None = None) -> tuple[list[Path], dict[Path, str]]:
    """Strip the mark from every file, then restore each one `check()` refuses until it reports no refusal.
    `check()` returns the generator's output text; `suite` is the directory `cases/...` paths in it are relative to.
    `measure(edition)` records an edition's status reading (status_reads.py --record): when the check says one is owed and
    none has been made since the marks last changed, it is made and the check run again; a test still refused for it after
    that is restored with the reason. Returns (cleared, {restored file: the reason}). Raises `Stopped` on a refusal it
    cannot place, one outside `cases/` or on no test this run cleared. That and every other exception leave each file as it
    was before the call."""
    kept = _Kept()
    try:
        return _clear(files, suite, check, measure, kept)
    except BaseException:
        kept.restore()
        raise


def _clear(files: list[Path], suite: Path, check: Callable[[], str], measure: Callable[[str], None] | None,
           kept: _Kept) -> tuple[list[Path], dict[Path, str]]:
    """`clear`'s rounds, each file read through `kept` before it is changed."""
    orig = {p: kept.file(p) for p in files}
    cleared = {p: True for p in files}
    reasons: dict[Path, str] = {}
    measured: set[str] = set()   # the editions whose reading was made since the marks last changed
    sidecars: dict[Path, tuple[Path, bytes]] = {}   # a cleared test's sidecar whose positions moved: (its path, its bytes)
    for p in files:
        text = orig[p].decode("utf-8")
        if (cid := CASE_ID.search(text)) and (sc := suite / "wiseowl" / "diagnostics" / f"{cid.group(1)}.json").is_file():
            before = kept.file(sc)
            if (moved := sidecar_after_strip(text, before.decode("utf-8"))) is not None:
                sidecars[p] = (sc, before)
                sc.write_bytes(moved.encode("utf-8"))
        p.write_bytes(strip_mark(text).encode("utf-8"))
    while True:
        out = check()
        # A cleared test whose recorded verdict the baseline lacks is reported against its baseline file as an out-of-date
        # record, not a refusal of the test (measurements.unbaselined_verdicts): `measurements.py record` (bring_current.py)
        # writes a cleared test's verdict into the baseline, and it can only do so once the test is cleared, so the check
        # must not hold the clearing back for it. Nor must a second compiler's verdict a test of the suite still owes
        # (`NO_VERDICT`): `held_back` keeps such a test out of the candidates before the first check.
        found = [r for r in refusals(out) if not r[0].startswith("baselines/")
                 and not (r[0].startswith("measurements/") and NO_VERDICT in r[2])]
        if not found:
            return [p for p in files if cleared[p]], reasons
        if measure is not None and (owed := status_owed(found) - measured):
            for edition in sorted(owed):
                kept.folder(suite / "wiseowl" / "status-reads" / edition)
                measure(edition)
            measured |= owed
            continue
        hit = 0
        for path, _line, why in found:
            at = suite / path
            if path.startswith("cases/") and path.endswith(".cob"):
                targets = [at]
            elif path.startswith("cases/") and path.endswith(".cpy"):  # every cleared test of its folder that names it
                targets = [q for q in files if q.parent == at.parent and cleared[q] and re.search(
                    r"\b" + re.escape(at.stem) + r"\b|" + re.escape(at.name), orig[q].decode("utf-8"), re.I)]
            else:
                targets = []
            for q in targets:
                if q in cleared and cleared[q]:
                    q.write_bytes(orig[q])
                    if q in sidecars:
                        sidecars[q][0].write_bytes(sidecars[q][1])
                    cleared[q] = False
                    reasons[q] = why
                    hit += 1
        if hit:
            measured.clear()
        if hit == 0:
            stop = [f"{p}:{n}: {why}" for p, n, why in found]
            raise Stopped("a refusal names no test this run cleared, and every file is as it was:\n" + "\n".join(stop[:8]),
                          {p: reasons.get(p, f"the run stopped on a refusal of no test it cleared: {stop[0]}") for p in files})


def listed_files(listing: Path, root: Path) -> set[Path]:
    """The test files `listing` names, one path relative to `root` a line; a name with no file is a FileNotFoundError."""
    named = {(root / x.strip()).resolve() for x in listing.read_text(encoding="utf-8").splitlines() if x.strip()}
    if missing := sorted(str(p) for p in named if not p.is_file()):
        raise FileNotFoundError(f"{listing} names no such test: {', '.join(missing[:5])}")
    return named


def held_back(cases: list[Any], measured: Any, populations: dict[str, set[str]]) -> dict[str, str]:
    """The candidates a second compiler's record holds back (`measurements.clearing_holds`): each one's path (relative to
    the suite, as `Case.path`) with its reasons."""
    import measurements
    return {Path(c.path).as_posix(): "; ".join(holds)
            for c in cases if (holds := measurements.clearing_holds(measured, c, populations))}


def _generate_check(root: Path) -> str:
    r = subprocess.run([sys.executable, str(root / "conformance-suite/harness/generate.py"), "--check"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace", cwd=root)
    return r.stdout + r.stderr


def _status_record(root: Path, edition: str) -> None:
    """Record `edition`'s status reading on this tree's built compiler (status_reads.py --record); a failed run is an error."""
    print(f"clear.py: recording the {edition} status reading", file=sys.stderr, flush=True)
    r = subprocess.run([sys.executable, str(root / "conformance-suite/harness/status_reads.py"), "--edition", edition, "--record"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace", cwd=root)
    if r.returncode != 0:
        raise RuntimeError(f"status_reads.py --edition {edition} --record failed:\n{(r.stdout + r.stderr)[-2000:]}")


def _repository_cases() -> tuple[list[Any], Any, dict[str, set[str]]]:
    """The tests as generate.py reads them, the measurements, and each held edition's second-compiler population."""
    import generate as g
    import measurements
    inputs, problems = g.repository_inputs()
    _, reader = g.generate(g.SUITE, inputs, problems, None, echo=False, report=False)
    measured = measurements.load_all(g.SUITE)
    return reader.cases, measured, measurements.populations(reader.cases, inputs.schema)


def write_report(report: Path, root: Path, cleared: Iterable[Path], reasons: dict[Path, str]) -> None:
    """`cleared.txt` and `refused.txt` of one run in the directory `report`, their paths relative to `root`."""
    report.mkdir(parents=True, exist_ok=True)
    rel = lambda p: p.relative_to(root).as_posix()  # noqa: E731
    (report / "cleared.txt").write_text("\n".join(rel(p) for p in cleared), encoding="utf-8", newline="\n")
    (report / "refused.txt").write_text(
        "\n".join(f"{rel(p)}\t{why}" for p, why in sorted(reasons.items())), encoding="utf-8", newline="\n")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("folders", nargs="*", help="directory names under conformance-suite/cases (default: every one)")
    ap.add_argument("--edition", required=True, help="the edition's spelling, as 85 or 2002")
    ap.add_argument("--from", dest="listing", type=Path, metavar="FILE", help="clear only the tests this file names, one path a line")
    ap.add_argument("--report", type=Path, metavar="DIR", help="write cleared.txt and refused.txt here")
    args = ap.parse_args(argv)
    root = Path(".").resolve()
    suite = root / "conformance-suite"
    cases, measured, populations = _repository_cases()
    marked = candidates(cases, args.edition, args.folders or None)
    if args.listing:
        try:
            named = listed_files(args.listing, root)
        except FileNotFoundError as e:
            ap.error(str(e))
        marked = [c for c in marked if (suite / c.path).resolve() in named]
    held = held_back(marked, measured, populations)
    files = [suite / c.path for c in marked if Path(c.path).as_posix() not in held]
    held_reasons = {suite / path: why for path, why in held.items()}
    try:
        cleared, reasons = clear(files, suite, lambda: _generate_check(root), lambda e: _status_record(root, e))
    except RuntimeError as e:
        print(f"clear.py: {e}", file=sys.stderr)
        if args.report:
            stopped = e.reasons if isinstance(e, Stopped) else {p: f"the run stopped: {e}".splitlines()[0] for p in files}
            write_report(args.report, root, [], stopped | held_reasons)
        return 1
    reasons |= held_reasons
    print(f"{args.edition}: {len(marked)} candidates; {len(cleared)} cleared; {len(held)} held back by a second "
          f"compiler's record; {len(files) - len(cleared)} refused by the lint")
    if args.report:
        write_report(args.report, root, cleared, reasons)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
