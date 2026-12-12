#!/usr/bin/env python3
"""group.py — the one migration of DESIGN-conformance-suite.md §6 step 2: one program per test becomes case files.

    python conformance-suite/harness/group.py [--suite DIR] [--main FILE] [--dry-run]

Run at the repository's suite root over the old format (a `*.cob` per test whose `*>--- conformance-case` block opens it,
its expected output `<id>[.<edition>][.<item>=<value>].out`), it rewrites every clause folder of both trees in place:

  * the tests of one folder and reference format are cut, in rule order, into case files of about 12 tests (at most 25)
    named for their folder (`compute-01.cob`), where no two tests share an outermost source-unit name, an external file
    name or an EXTERNAL data name (§3 "Independence");
  * a test that returns to the driver (§3) is rewritten: STOP RUN becomes EXIT PROGRAM in a test accepted at 85, otherwise
    GOBACK (§2023:14.9.14 EXIT, §2023:14.9.18 GOBACK), and each program the test ends with no END marker gets one, since
    another test follows it. A test it cannot rewrite with certainty, a test of the clauses whose subject is the end of
    the run unit, one with `build` or `servers`, and an accepted test of `_unassigned/` is marked `main: yes` and keeps its text;
  * each test's expected outputs become its SECTION of the file's `<file>.out`, `<file>.<edition>.out` and
    `<file>.<item>=<value>.out`, the same section as before, headers added; and its block loses `source-format`, which
    the file's block holds.

A test with a CR in its text keeps a case file of its own under its own name, so the attribute lines of `.gitattributes`
that keep its bytes still match. The tool refuses a tree already in the new form, so it runs once.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

HARNESS = Path(__file__).resolve().parent
SUITE = HARNESS.parent
sys.path.insert(0, str(HARNESS))

import casefile  # noqa: E402
import cobol_source as cobol  # noqa: E402

LEGACY_OPEN = "*>--- conformance-case"
LEGACY_FIELDS = {**casefile.TEST_FIELDS, "source-format": "scalar"}
LEGACY_FIELDS.pop("main")
TREES = (Path("cases"), Path("wiseowl") / "cases")
UNASSIGNED = "_unassigned"
#: The clauses whose subject is where control goes at the end of a run unit (§3 "What runs alone"): their tests run as main programs.
MAIN_FOLDERS = re.compile(r"-(EXIT|GOBACK|STOP)(-|$)", re.IGNORECASE)
#: The size a case file is cut at (§3 "Grouping": about 12, at most 25).
TARGET = 12
OUT_PART = re.compile(r"^(?P<item>[0-9]+)=(?P<value>[a-z0-9]+(?:-[a-z0-9]+)*)$")
EDITIONS = ("85", "2002", "2014", "2023")


@dataclass
class Legacy:
    """One test of the old form: its block's fields, its program text, and its expected outputs by file key."""

    path: Path
    fields: dict
    form: str
    text: str
    outputs: dict[tuple[str | None, tuple[tuple[int, str], ...]], str] = field(default_factory=dict)
    main: bool = False
    why_main: str | None = None
    #: The lines of the old header: a position in the test's refusal entry counted them, the test's text does not.
    header_lines: int = 0

    @property
    def id(self) -> str:
        return self.fields["id"]

    @property
    def fmt(self) -> str:
        return self.fields.get("source-format", self.form)


def read_legacy(path: Path) -> Legacy:
    raw = path.read_bytes().decode("utf-8")
    lines = raw.split("\n")
    form, first = casefile.block_line(lines[0].rstrip("\r"))
    if form is None or first != LEGACY_OPEN:
        raise ValueError(f"{path}: not a conformance-case file (already a case file?)")
    problems: list[tuple[int, str]] = []
    block = casefile._read_block([line.rstrip("\r") for line in lines], 0, LEGACY_FIELDS, problems, "test")
    if block is None or problems:
        raise ValueError(f"{path}: {problems}")
    return Legacy(path, block.fields, form, "\n".join(lines[block.end_line:]), header_lines=block.end_line)


def read_outputs(test: Legacy, folder: Path, editions: tuple[str, ...] = EDITIONS) -> None:
    """The expected-output files `<id>[.<edition>][.<item>=<value>...].out` of `test` into `test.outputs`, each as the text
    the comparison reads (`normalize`: LF line ends, no trailing spaces, no trailing newline)."""
    stem = test.id
    for out in sorted(folder.glob(stem + ".*out")):
        parts = out.name[len(stem):-len(".out")]
        if not out.name.endswith(".out") or not (parts == "" or parts.startswith(".")):
            continue
        items = [p for p in parts.split(".") if p] if parts else []
        edition = items.pop(0) if items and items[0] in editions else None
        assignment = []
        for p in items:
            m = OUT_PART.match(p)
            if not m:
                raise ValueError(f"{out}: {p!r} is neither an edition nor <item>=<value>")
            assignment.append((int(m.group("item")), m.group("value")))
        text = out.read_bytes().decode("utf-8").replace("\r\n", "\n")
        test.outputs[(edition, tuple(sorted(assignment)))] = normalize(text)


def normalize(text: str) -> str:
    """The comparison's normalization (run.py `normalize`): the section stored is what the comparison reads."""
    return "\n".join(line.rstrip(" ") for line in text.replace("\r\n", "\n").split("\n")).rstrip("\n")


# ── making a test return to the driver ──────────────────────────────────────────────────────────────────────────────────

_STOP_RUN = re.compile(r"""("(?:[^"]|"")*"|'(?:[^']|'')*')|\bSTOP\s+RUN\b""", re.IGNORECASE)
_UNIT_KINDS = {"PROGRAM-ID": "PROGRAM", "FUNCTION-ID": "FUNCTION", "CLASS-ID": "CLASS", "INTERFACE-ID": "INTERFACE"}


def returns_to_driver(text: str, fmt: str, at85: bool) -> tuple[str | None, str]:
    """`text` rewritten to return to the driver (§3), or (None, why) when that cannot be done with certainty. STOP RUN
    becomes EXIT PROGRAM when the test is accepted at 85, else GOBACK; the program left with no END marker gets one."""
    tokens = cobol.tokenize(cobol.read_lines(text, fmt))
    lines = text.split("\n")
    stops = [(i, t) for i, t in enumerate(tokens) if t.kind == cobol.WORD and t.upper == "STOP"]
    replacement = "EXIT PROGRAM" if at85 else "GOBACK"
    edited: set[int] = set()
    for i, t in stops:
        nxt = tokens[i + 1] if i + 1 < len(tokens) else None
        if nxt is None or nxt.kind != cobol.WORD or nxt.upper != "RUN" or nxt.line != t.line:
            return None, f"a STOP statement that is not `STOP RUN` on one line (line {t.line})"
        if i + 2 < len(tokens) and tokens[i + 2].kind == cobol.WORD and tokens[i + 2].upper == "WITH":
            return None, f"a STOP RUN WITH status (line {t.line}): GOBACK WITH needs a later edition than STOP RUN WITH"
        edited.add(t.line - 1)
    for n in sorted(edited):
        new = _STOP_RUN.sub(lambda m: m.group(1) or replacement, lines[n])
        if fmt == "fixed" and len(new.rstrip("\r")) > cobol.FIXED_TEXT_END:
            return None, f"line {n + 1} would run past column {cobol.FIXED_TEXT_END}"
        lines[n] = new
    # END markers: a unit with none can only be the last, and the last of a group's tests needs one too.
    stack: list[tuple[str, str]] = []
    for i, t in enumerate(tokens):
        if t.kind != cobol.WORD:
            continue
        if t.upper in _UNIT_KINDS and i + 2 < len(tokens) and tokens[i + 1].kind == cobol.PERIOD:
            name = tokens[i + 2]
            if name.kind != cobol.WORD:
                return None, f"a unit named by a literal (line {name.line})"
            stack.append((_UNIT_KINDS[t.upper], name.text))
        elif t.upper == "END" and i + 1 < len(tokens) and tokens[i + 1].upper in _UNIT_KINDS.values():
            if not stack:
                return None, f"an END marker with no unit (line {t.line})"
            stack.pop()
    if len(stack) > 1:
        return None, "more than one unit without its END marker"
    if stack:
        kind, name = stack[0]
        while lines and not lines[-1].strip():
            lines.pop()
        lines.append(("       " if fmt == "fixed" else "") + f"END {kind} {name}.")
        lines.append("")
    result = "\n".join(lines)
    after = cobol.tokenize(cobol.read_lines(result, fmt))
    if casefile.entry_program(after) is None:
        return None, "no program definition that is not a prototype for the driver to CALL"
    if casefile.unended_units(after):
        return None, "a unit still has no END marker after the rewrite"
    if casefile.stop_statement(after) is not None:
        return None, "a STOP statement the rewrite does not reach"
    return result, ""


# ── cutting a folder into case files ─────────────────────────────────────────────────────────────────────────────────────

def slug(folder: str) -> str:
    """The name a folder's case files take: its name part, lower case (`14.9.8-COMPUTE` -> `compute`)."""
    name = folder.split("-", 1)[1] if "-" in folder else folder
    return re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")


def shared(test_text: str, fmt: str) -> tuple[set[str], set[str]]:
    """The outermost unit names and shared names (casefile.shared_names) of a test's text."""
    tokens = cobol.tokenize(cobol.read_lines(test_text, fmt))
    return {n for n in casefile.program_names(tokens)}, casefile.shared_names(tokens)


def cut(tests: list[Legacy]) -> list[list[Legacy]]:
    """The tests, in rule order, cut into runs of about TARGET tests that share no unit name or external name."""
    ordered = sorted(tests, key=lambda t: (",".join(t.fields.get("rules", [])) or "~", t.id))
    groups: list[list[Legacy]] = []
    names: set[str] = set()
    for test in ordered:
        units, external = shared(test.text, test.fmt)
        keys = (units | external) if not test.main and test.fields.get("accept") else set()
        if not groups or len(groups[-1]) >= TARGET or (keys & names):
            groups.append([])
            names = set()
        groups[-1].append(test)
        names |= keys | {casefile.DRIVER_NAME}
    return groups


def block_of(test: Legacy, fmt: str) -> list[str]:
    fields = {k: v for k, v in test.fields.items() if k != "source-format"}
    if test.main:
        fields["main"] = "yes"
    return casefile.test_block_lines(fields, fmt)


def case_file(group: list[Legacy], fmt: str) -> str:
    out = casefile.file_block_lines(fmt)
    for test in group:
        out.extend(block_of(test, fmt))
        body = test.text
        out.append(body[:-1] if body.endswith("\n") else body)
    return "\n".join(out) + "\n"


def out_files(group: list[Legacy]) -> dict[tuple[str | None, tuple[tuple[int, str], ...]], list[tuple[str, str]]]:
    keys: dict = {}
    for test in group:
        for key, text in test.outputs.items():
            keys.setdefault(key, []).append((test.id, text))
    return keys


def out_name(stem: str, key: tuple[str | None, tuple[tuple[int, str], ...]]) -> str:
    edition, assignment = key
    return stem + (f".{edition}" if edition else "") + "".join(f".{i}={v}" for i, v in assignment) + ".out"


def classify(test: Legacy, tree: Path, folder: str, main_ids: set[str]) -> None:
    """Decide whether the test returns to the driver or runs as a main program (§3 "What runs alone"), and rewrite its text."""
    accepted = bool(test.fields.get("accept"))
    if not accepted:
        return
    if test.id in main_ids:
        test.main, test.why_main = True, "named in the main list"
    elif folder == UNASSIGNED:
        test.main, test.why_main = True, "in _unassigned/"
    elif MAIN_FOLDERS.search(folder):
        test.main, test.why_main = True, "its clause is the end of the run unit"
    elif "build" in test.fields or "servers" in test.fields:
        test.main, test.why_main = True, "a multi-unit WiseOwl test"
    elif not entry_runs(test):
        test.main, test.why_main = True, "its first program has no Procedure Division, so nothing of it runs"
    elif (why := alone_why(test)) is not None:
        test.main, test.why_main = True, why
    else:
        new, why = returns_to_driver(test.text, test.fmt, "85" in test.fields.get("accept", []))
        if new is None:
            test.main, test.why_main = True, why
        else:
            test.text = new


def alone_why(test: Legacy) -> str | None:
    """Why the test cannot share a run with another (§3 "What runs alone"): what `casefile.runs_alone_why` finds, and a
    prototype, which must precede every other source unit of a compilation group (§2023:11.10.2), the driver among them."""
    tokens = cobol.tokenize(cobol.read_lines(test.text, test.fmt))
    if why := casefile.runs_alone_why(tokens):
        return why
    if any(t.kind == cobol.WORD and t.upper == "PROTOTYPE" for t in tokens):
        return "it holds a prototype, which precedes every other source unit of a compilation group"
    return None


_POSITION = re.compile(r"\((?P<line>\d+),(?P<col>\d+)\)")
_AT_LINE = re.compile(r"\bat line (?P<line>\d+)")


def shift_positions(expect: str, header_lines: int) -> str:
    """`expect`, a refusal's expected text, with each source position it names counted from the test's own first line:
    the old file's lines began with the header (`(line,col)` and `at line N`)."""
    expect = _POSITION.sub(lambda m: f"({int(m['line']) - header_lines},{m['col']})", expect)
    return _AT_LINE.sub(lambda m: f"at line {int(m['line']) - header_lines}", expect)


def entry_runs(test: Legacy) -> bool:
    """Whether a run of the test's first program can display: it has a Procedure Division of its own (casefile.entry_runs)."""
    return casefile.entry_runs(cobol.tokenize(cobol.read_lines(test.text, test.fmt)))


_ENDS_RUN = re.compile(r"^(\s+)(STOP\s+RUN|GOBACK|EXIT\s+PROGRAM)\s*\.?\s*$", re.IGNORECASE)
_NAME = re.compile(r"^\s+[A-Za-z0-9][A-Za-z0-9-]*(\s+SECTION)?\s*\.\s*$", re.IGNORECASE)


def _first_statement(lines: list[str]) -> int | None:
    """The index of the first statement line of the first Procedure Division, past its header sentence and the section
    and paragraph names that open it; None when the text has no such line, or the division opens with declaratives."""
    code = [n for n, line in enumerate(lines) if line.strip() and not line.lstrip().startswith("*>")
            and not (len(line) > 6 and line[6] in "*/")]
    header = next((n for n in code if re.match(r"^\s+PROCEDURE\s+DIVISION\b", lines[n], re.IGNORECASE)), None)
    if header is None:
        return None
    n = header
    while not lines[n].rstrip().rstrip("\r").endswith("."):
        n += 1
    for m in (m for m in code if m > n):
        if re.match(r"^\s+DECLARATIVES\b", lines[m], re.IGNORECASE):
            return None
        if not _NAME.match(lines[m].rstrip("\r")):
            return m
    return None


def give_a_line(test: Legacy) -> bool:
    """An accepted test whose every expected output is empty displays nothing, so a run that never started would pass it (§3
    "Labelled output"): it displays OK as the first statement of its Procedure Division, since a run that ends in an error
    of its own before the program's last statement (a compile-only test of a statement on files that do not exist) must
    still have displayed it."""
    if not test.fields.get("accept") or any(text.strip() for text in test.outputs.values()):
        return False
    lines = test.text.split("\n")
    at = _first_statement(lines)
    if at is None:   # declaratives open the division: the statement that ends the first program is the place
        at = next((n for n, line in enumerate(lines) if _ENDS_RUN.match(line.rstrip("\r"))), None)
    if at is None:
        return False
    indent = re.match(r"\s*", lines[at]).group(0)
    lines.insert(at, f'{indent}DISPLAY "OK"')
    test.text = "\n".join(lines)
    for key in list(test.outputs) or [(None, ())]:
        test.outputs[key] = "OK"
    return True


def migrate(suite: Path, main_ids: set[str], dry_run: bool = False) -> dict[str, int]:
    stats = {"tests": 0, "files": 0, "main": 0}
    taken: set[str] = set()
    for tree in TREES:
        base = suite / tree
        if not base.is_dir():
            continue
        for folder in sorted(p for p in base.iterdir() if p.is_dir()):
            cobs = sorted(folder.glob("*.cob"))
            if not cobs:
                continue
            tests = [read_legacy(c) for c in cobs]
            for test in tests:
                read_outputs(test, folder)
                if entry_runs(test):
                    give_a_line(test)
                classify(test, tree, folder.name, main_ids)
            stats["tests"] += len(tests)
            stats["main"] += sum(t.main for t in tests)
            plan: list[tuple[str, str, list[Legacy]]] = []   # (file stem, format, tests)
            alone = [t for t in tests if "\r" in t.text or folder.name == UNASSIGNED]
            together = [t for t in tests if t not in alone]
            for t in alone:
                plan.append((t.id, t.fmt, [t]))
            for fmt in ("fixed", "free"):
                subset = [t for t in together if t.fmt == fmt]
                for n, group in enumerate(cut(subset), start=1):
                    stem = f"{slug(folder.name)}{'-wo' if tree.name == 'cases' and tree.parent.name == 'wiseowl' else ''}"
                    stem += f"{'-free' if fmt == 'free' else ''}-{n:02d}"
                    plan.append((stem, fmt, group))
            clause = re.sub(r"[^a-z0-9]+", "-", folder.name.split("-", 1)[0].lower()).strip("-")
            named = []
            for stem, fmt, group in plan:
                if stem in taken and group[0].id != stem:
                    stem = f"{stem}-{clause}"   # two clauses' folders share a name part: the clause tells them apart
                if stem in taken:
                    raise ValueError(f"the case file name {stem} is taken (folder {folder})")
                taken.add(stem)
                named.append((stem, fmt, group))
            plan = named
            stats["files"] += len(plan)
            if dry_run:
                continue
            for test in tests:
                entry = suite / "wiseowl" / "diagnostics" / f"{test.id}.json"
                if entry.is_file():
                    raw = entry.read_text(encoding="utf-8")
                    expect = json.loads(raw).get("expect", "")
                    moved = shift_positions(expect, test.header_lines)
                    if moved != expect:
                        entry.write_text(raw.replace(json.dumps(expect, ensure_ascii=False)[1:-1],
                                                     json.dumps(moved, ensure_ascii=False)[1:-1], 1),
                                         encoding="utf-8", newline="")
                test.path.unlink()
                for out in folder.glob(test.id + ".*out"):
                    parts = out.name[len(test.id):-len(".out")]
                    if out.name.endswith(".out") and (parts == "" or parts.startswith(".")):
                        out.unlink()
            for stem, fmt, group in plan:
                (folder / f"{stem}.cob").write_text(case_file(group, fmt), encoding="utf-8", newline="")
                for key, sections in out_files(group).items():
                    ordered = [(t.id, dict(sections)[t.id]) for t in group if t.id in dict(sections)]
                    text = casefile.render_out((i, s + "\n" if s else "") for i, s in ordered)
                    (folder / out_name(stem, key)).write_text(text, encoding="utf-8", newline="")
    return stats


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--suite", type=Path, default=SUITE, help="the suite root (default: this repository's)")
    ap.add_argument("--main", type=Path, help="a file of test ids, one per line, that run as main programs")
    ap.add_argument("--dry-run", action="store_true", help="count the files and tests, write nothing")
    args = ap.parse_args(argv)
    ids = set(args.main.read_text(encoding="utf-8").split()) if args.main else set()
    stats = migrate(args.suite, ids, args.dry_run)
    print(f"group: {stats['tests']} test(s) into {stats['files']} case file(s), {stats['main']} marked main"
          f"{' (dry run: nothing written)' if args.dry_run else ''}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
