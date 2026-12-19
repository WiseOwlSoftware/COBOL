#!/usr/bin/env python3
"""clear.py — STAGE 2's CLEARING TOOL, one mechanism for every edition: drop `portable: unverified` from the tests an
edition accepts and restore every test the evidence does not carry (DESIGN-conformance-suite.md §8 Stage 2; kb/Work
PB6562, PB6046).

    python conformance-suite/harness/clear.py --edition <85|2002|...> [--report DIR] [<case folder name> ...]
        run at the repository root; a folder name is a directory of conformance-suite/cases, e.g.
        `VI.6.18@1985-INSPECT-STATEMENT`; with no folder named, every folder of conformance-suite/cases

A test is CLEARED at an edition when (a) its portability lint passes (§3.3), (b) WiseOwl passes it there (a failure
record withdraws it at that edition, `Case.cleared_at`), (c) its expected output is the one the edition's text gives
its rule and (d) its second compiler's verdict is recorded at every edition it accepts whose population holds it, a
failure adjudicated as the compiler's against that edition's text (`measurements.clearing_holds`): a PASS of a second,
independent compiler corroborates (c), and a failure whose cause is unclassified, a non-portable test or an expectation
defect contradicts or leaves open what (c) needs. The tool applies (d) and (a) to the marked tests the edition accepts:
a test (d) holds back keeps its mark with the record's reason; from every other one the mark is removed,
`generate.py --check` (the one reader of the headers and the one portability lint, §10) is run, and every test it
REFUSES is put back as it was, with the lint's own reason, until the check is GREEN. A refusal inside a library text
(`.cpy`) restores each test of that folder that names the text. It adds no judgement: a test held back stays
unverified, and its reason is the residue's cause (`rewrite.py` reaches the numeric DISPLAY refusals; a second-compiler
failure is adjudicated in its record; the rest is bucketed one note per cause).

OUTPUT: the count line, and with `--report DIR` two files there: `cleared.txt` (one repository-relative path a line) and
`refused.txt` (path, a tab, the reason: the lint's, or the second compiler's record). An input it cannot resolve (a
refusal it cannot place on a test it cleared) fails loudly: the folders are left as the last round wrote them and the
exit status is 1, never a half-reported GREEN.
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
UNASSIGNED = "_unassigned"   # generate.UNASSIGNED: a test of no clause joins no suite, so clearing it changes nothing


def candidates(cases: Iterable[Any], edition: str, folders: list[str] | None = None) -> list[Any]:
    """The marked tests of `cases/` (generate.py's Case) accepted at `edition`, of `folders` when named, in path order."""
    return sorted((c for c in cases
                   if c.tree == "cases" and not c.portable and edition in c.accept and c.folder != UNASSIGNED
                   and (folders is None or c.folder in folders)), key=lambda c: Path(c.path).as_posix())


def strip_mark(text: str) -> str:
    return MARK.sub("", text, count=1)


def refusals(output: str) -> list[tuple[str, int, str]]:
    """Every `REFUSED <path>:<line>: <reason>` line of one `generate.py --check` run, its path relative to the suite."""
    return [(path.removeprefix("conformance-suite/"), int(n), why)
            for path, n, why in REFUSED.findall(output.replace("\\", "/"))]


def clear(files: list[Path], suite: Path, check: Callable[[], str]) -> tuple[list[Path], dict[Path, str]]:
    """Strip the mark from every file, then restore each one `check()` refuses until it reports no refusal.
    `check()` returns the generator's output text; `suite` is the directory `cases/...` paths in it are relative to.
    Returns (cleared, {restored file: the lint's reason}). Raises RuntimeError on a refusal it cannot place: one outside
    `cases/`, or one on no test this run cleared."""
    orig = {p: p.read_bytes() for p in files}
    cleared = {p: True for p in files}
    reasons: dict[Path, str] = {}
    for p in files:
        p.write_bytes(strip_mark(orig[p].decode("utf-8")).encode("utf-8"))
    while True:
        out = check()
        found = refusals(out)
        if not found:
            return [p for p in files if cleared[p]], reasons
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
                    cleared[q] = False
                    reasons[q] = why
                    hit += 1
        if hit == 0:
            raise RuntimeError("a refusal names no test this run cleared:\n" + "\n".join(
                f"{p}:{n}: {why}" for p, n, why in found[:8]))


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


def _repository_cases() -> tuple[list[Any], Any, dict[str, set[str]]]:
    """The tests as generate.py reads them, the measurements, and each held edition's second-compiler population."""
    import generate as g
    import measurements
    inputs, problems = g.repository_inputs()
    _, reader = g.generate(g.SUITE, inputs, problems, None, echo=False, report=False)
    measured = measurements.load_all(g.SUITE)
    return reader.cases, measured, measurements.populations(reader.cases, inputs.schema)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("folders", nargs="*", help="directory names under conformance-suite/cases (default: every one)")
    ap.add_argument("--edition", required=True, help="the edition's spelling, as 85 or 2002")
    ap.add_argument("--report", type=Path, metavar="DIR", help="write cleared.txt and refused.txt here")
    args = ap.parse_args(argv)
    root = Path(".").resolve()
    suite = root / "conformance-suite"
    cases, measured, populations = _repository_cases()
    marked = candidates(cases, args.edition, args.folders or None)
    held = held_back(marked, measured, populations)
    files = [suite / c.path for c in marked if Path(c.path).as_posix() not in held]
    try:
        cleared, reasons = clear(files, suite, lambda: _generate_check(root))
    except RuntimeError as e:
        print(f"clear.py: {e}", file=sys.stderr)
        return 1
    reasons |= {suite / path: why for path, why in held.items()}
    print(f"{args.edition}: {len(marked)} candidates; {len(cleared)} cleared; {len(held)} held back by a second "
          f"compiler's record; {len(files) - len(cleared)} refused by the lint")
    if args.report:
        args.report.mkdir(parents=True, exist_ok=True)
        rel = lambda p: p.relative_to(root).as_posix()  # noqa: E731
        (args.report / "cleared.txt").write_text("\n".join(rel(p) for p in cleared), encoding="utf-8", newline="\n")
        (args.report / "refused.txt").write_text(
            "\n".join(f"{rel(p)}\t{why}" for p, why in sorted(reasons.items())), encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
