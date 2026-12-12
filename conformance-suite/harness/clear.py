#!/usr/bin/env python3
"""clear.py — STAGE 2's FIRST CLEARING TOOL: drop `portable: unverified` from the 1985 tests of named case folders and
restore every test the portability lint still refuses (DESIGN-conformance-suite.md §8 Stage 2; kb/Work PB6562, PB6046).

    python conformance-suite/harness/clear.py [--report DIR] <case folder name> [<case folder name> ...]
        run at the repository root; a folder name is a directory of conformance-suite/cases, e.g. `VI.6.18@1985-INSPECT-STATEMENT`

A test is CLEARED when its portability lint passes (§3.3), WiseOwl passes it at 85, its expected output is the one the
1985 read recorded for its row and its GnuCOBOL verdict is recorded. This tool does the first step for the lot: a test
accepted at 85 and marked `portable: unverified` has the mark removed, `generate.py --check` (the one reader of the
headers and the one portability lint, §10) is run, and every test it REFUSES is put back as it was, with the lint's own
reason, until the check is GREEN. A refusal inside a library text (`.cpy`) restores each test of that folder that
names the text. It adds no judgement: a test the lint refuses stays unverified, and the reason is the residue's cause
(`rewrite.py` reaches the numeric DISPLAY refusals; the rest is bucketed one note per cause).

OUTPUT: the count line, and with `--report DIR` two files there: `cleared.txt` (one repository-relative path a line) and
`refused.txt` (path, a tab, the lint's reason). An input it cannot resolve (a refusal it cannot place on a test) fails
loudly: the folders are left as the last round wrote them and the exit status is 1, never a half-reported GREEN.
"""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

MARK = re.compile(r"^(      )?\*> portable: unverified\r?\n", re.M)
#: An `accept` that names 85: a list holding it, or `{from: 85}` (the other spelling of an edition set, generate.py `_editions`).
ACCEPT_85 = re.compile(r"^(      )?\*> accept: (?:\[[^\]]*\b85\b|\{from: 85\})", re.M)
REFUSAL = re.compile(r"REFUSED\s+(?:conformance-suite/)?(cases/[^\s:]+?\.(?:cob|cpy)):(\d+): (.*)")


def candidates(cases: Path, folders: list[str]) -> list[Path]:
    """The tests of `folders` that carry the mark and are accepted at 85, in path order."""
    out = []
    for f in folders:
        for p in sorted((cases / f).glob("*.cob")):
            text = p.read_bytes().decode("utf-8")
            if MARK.search(text) and ACCEPT_85.search(text):
                out.append(p)
    return out


def strip_mark(text: str) -> str:
    return MARK.sub("", text, count=1)


def refusals(output: str) -> list[tuple[str, int, str]]:
    """The generator's `REFUSED <path>:<line>: <reason>` lines of one `--check` run."""
    return [(p, int(n), why) for p, n, why in REFUSAL.findall(output.replace("\\", "/"))]


def clear(files: list[Path], suite: Path, check) -> tuple[list[Path], dict[Path, str]]:
    """Strip the mark from every file, then restore each one `check()` refuses until it reports no refusal.
    `check()` returns the generator's output text; `suite` is the directory `cases/...` paths in it are relative to.
    Returns (cleared, {restored file: the lint's reason}). Raises RuntimeError on a refusal it cannot place."""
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
            if path.endswith(".cob"):
                targets = [at]
            else:  # a library text: every cleared test of its folder that names it
                targets = [q for q in files if q.parent == at.parent and cleared[q] and re.search(
                    r"\b" + re.escape(at.stem) + r"\b|" + re.escape(at.name), orig[q].decode("utf-8"), re.I)]
            for q in targets:
                if q in cleared and cleared[q]:
                    q.write_bytes(orig[q])
                    cleared[q] = False
                    reasons[q] = why
                    hit += 1
        if hit == 0:
            raise RuntimeError("a refusal names no test this run cleared:\n" + "\n".join(out.splitlines()[:8]))


def _generate_check(root: Path) -> str:
    r = subprocess.run([sys.executable, str(root / "conformance-suite/harness/generate.py"), "--check"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace", cwd=root)
    return r.stdout + r.stderr


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("folders", nargs="+", help="directory names under conformance-suite/cases")
    ap.add_argument("--report", type=Path, metavar="DIR", help="write cleared.txt and refused.txt here")
    args = ap.parse_args(argv)
    root = Path(".").resolve()
    suite = root / "conformance-suite"
    files = candidates(suite / "cases", args.folders)
    try:
        cleared, reasons = clear(files, suite, lambda: _generate_check(root))
    except RuntimeError as e:
        print(f"clear.py: {e}", file=sys.stderr)
        return 1
    print(f"{len(files)} candidates; {len(cleared)} cleared; {len(files) - len(cleared)} refused by the lint")
    if args.report:
        args.report.mkdir(parents=True, exist_ok=True)
        rel = lambda p: p.relative_to(root).as_posix()  # noqa: E731
        (args.report / "cleared.txt").write_text("\n".join(rel(p) for p in cleared), encoding="utf-8", newline="\n")
        (args.report / "refused.txt").write_text(
            "\n".join(f"{rel(p)}\t{why}" for p, why in reasons.items()), encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
