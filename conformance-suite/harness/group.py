#!/usr/bin/env python3
"""group.py — the one migration of DESIGN-conformance-suite.md §6 step 2: one program per test becomes case files.

    python conformance-suite/harness/group.py [--suite DIR] [--main FILE] [--dry-run]
    python conformance-suite/harness/group.py --self-test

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
import re
import sys
import tempfile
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
    return Legacy(path, block.fields, form, "\n".join(lines[block.end_line:]))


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
    else:
        new, why = returns_to_driver(test.text, test.fmt, "85" in test.fields.get("accept", []))
        if new is None:
            test.main, test.why_main = True, why
        else:
            test.text = new


_ENDS_RUN = re.compile(r"^(\s+)(STOP\s+RUN|GOBACK|EXIT\s+PROGRAM)\s*\.?\s*$", re.IGNORECASE)


def give_a_line(test: Legacy) -> bool:
    """An accepted test whose every expected output is empty displays nothing, so a run that never started would pass it (§3
    "Labelled output"): it displays OK before the statement that ends its first program."""
    if not test.fields.get("accept") or any(text.strip() for text in test.outputs.values()):
        return False
    lines = test.text.split("\n")
    for n, line in enumerate(lines):
        m = _ENDS_RUN.match(line.rstrip("\r"))
        if m:
            lines.insert(n, f'{m.group(1)}DISPLAY "OK"')
            test.text = "\n".join(lines)
            for key in list(test.outputs) or [(None, ())]:
                test.outputs[key] = "OK"
            return True
    return False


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


def self_test() -> int:
    failed: list[str] = []

    def check(name: str, ok: bool, got: object = None) -> None:
        if not ok:
            failed.append(f"{name}: {got!r}" if got is not None else name)

    fixed = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. ONE.\n       PROCEDURE DIVISION.\n       MAIN.\n"
             '           DISPLAY "STOP RUN" WITH NO ADVANCING\n           STOP RUN.\n')
    new, why = returns_to_driver(fixed, "fixed", True)
    check("STOP RUN becomes EXIT PROGRAM outside a literal; the END marker is added",
          new is not None and 'DISPLAY "STOP RUN"' in new and "           EXIT PROGRAM." in new
          and new.rstrip().endswith("END PROGRAM ONE."), (new, why))
    new, _ = returns_to_driver(fixed, "fixed", False)
    check("at 2002 and later it is GOBACK", new is not None and "           GOBACK." in new, new)
    two = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. A.\n       PROCEDURE DIVISION.\n           CALL \"B\".\n"
           "           STOP RUN.\n       END PROGRAM A.\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. B.\n"
           "       PROCEDURE DIVISION.\n           STOP RUN.\n")
    new, _ = returns_to_driver(two, "fixed", False)
    check("a callee's STOP RUN returns too, and only the unit that lacks it gets an END marker",
          new is not None and new.count("GOBACK") == 2 and new.count("END PROGRAM") == 2
          and new.rstrip().endswith("END PROGRAM B."), new)
    split = "       PROGRAM-ID. X.\n       PROCEDURE DIVISION.\n           STOP\n               RUN.\n"
    check("a STOP RUN over two lines is not rewritten", returns_to_driver(split, "fixed", True)[0] is None)
    check("a literal-named unit is not rewritten", returns_to_driver(
        '       PROGRAM-ID. "lit".\n       PROCEDURE DIVISION.\n           STOP RUN.\n', "fixed", True)[0] is None)
    check("slug", slug("14.9.8-COMPUTE") == "compute" and slug("VI.6.18@1985-INSPECT-STATEMENT") == "inspect-statement")

    with tempfile.TemporaryDirectory() as d:
        suite = Path(d)
        folder = suite / "cases" / "14.9.8-COMPUTE"
        folder.mkdir(parents=True)
        for n in ("a", "b"):
            (folder / f"{n}.cob").write_text(
                "      *>--- conformance-case\n      *> id: " + n + "\n      *> rules: [GR-1.1-1]\n      *> accept: [85, 2002]\n"
                "      *> source-format: fixed\n      *>---\n"
                + fixed.replace("ONE", "P" + n.upper()), encoding="utf-8", newline="")
            (folder / f"{n}.out").write_text("STOP RUN\n", encoding="utf-8", newline="")
        (folder / "a.2002.out").write_text("x \n", encoding="utf-8", newline="")
        stats = migrate(suite, set())
        check("one case file holds both tests", stats == {"tests": 2, "files": 1, "main": 0}, stats)
        cf, problems = casefile.read_file((folder / "compute-01.cob").read_text(encoding="utf-8"))
        check("the case file reads", cf is not None and not problems and [t.id for t in cf.tests] == ["a", "b"], problems)
        sections, problems = casefile.read_out((folder / "compute-01.out").read_text(encoding="utf-8"))
        check("the file's .out holds each test's section", sections == [("a", "STOP RUN\n"), ("b", "STOP RUN\n")]
              and not problems, sections)
        narrow, _ = casefile.read_out((folder / "compute-01.2002.out").read_text(encoding="utf-8"))
        check("a narrower file holds only the sections that differ", narrow == [("a", "x\n")], narrow)
        check("the old files are gone", not (folder / "a.cob").exists() and not (folder / "a.out").exists())
        try:
            migrate(suite, set())
            check("a tree already in the new form is refused", False)
        except ValueError:
            pass

    for f in failed:
        print(f"  FAIL {f}")
    print(f"=== group self-test: {'GREEN' if not failed else f'RED — {len(failed)} failed'} ===")
    return 1 if failed else 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--suite", type=Path, default=SUITE, help="the suite root (default: this repository's)")
    ap.add_argument("--main", type=Path, help="a file of test ids, one per line, that run as main programs")
    ap.add_argument("--dry-run", action="store_true", help="count the files and tests, write nothing")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()
    ids = set(args.main.read_text(encoding="utf-8").split()) if args.main else set()
    stats = migrate(args.suite, ids, args.dry_run)
    print(f"group: {stats['tests']} test(s) into {stats['files']} case file(s), {stats['main']} marked main"
          f"{' (dry run: nothing written)' if args.dry_run else ''}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
