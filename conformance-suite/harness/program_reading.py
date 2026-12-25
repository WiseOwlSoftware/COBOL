"""What the suite generator learns from the TEXT of one test (DESIGN-conformance-suite.md §3, §4): its words, the names it
defines, the program the compiler reads as a line of words, where it observes an exception or reads standard input, its marked
line, and every refusal its text alone draws (an undeclared COPY, the marked line, a result line a terminal may cut in a
test that shows a screen, the portability lint of §3.3).

`read` is a function of one value, `Program`, and of the code of the modules in `READERS`: it opens no file and reads no
inventory. So a reading holds wherever the same program is read by the same code, and `Store` keeps it: a test whose text did not
change costs a lookup, in every worktree and every test process of the host. A changed test, library text, header fact or reader
has another key, so nothing is ever invalidated and no stale reading can be found. The store holds nothing that `read` cannot make
again; deleting its file costs one full reading.

Standard library only (§5).
"""
from __future__ import annotations

import codecs
import hashlib
import json
import os
import re
import sqlite3
import sys
import time
import zlib
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Any

import cobol_source as cobol
import cobol_text
import implementor_names
import marked_elements
import reach
import requires

HARNESS = Path(__file__).resolve().parent

#: The modules whose code a reading depends on: this one and every harness module it reads a program through.
READERS = ("program_reading.py", "cobol_source.py", "cobol_text.py", "implementor_names.py", "marked_elements.py", "reach.py", "requires.py")

#: What marks a flagged test's line (§3.2), by reference format.
FIXED_MARK = "<<"
FREE_MARK = re.compile(r"\*>\s*<<\s*$")


@dataclass(frozen=True)
class Declared:
    """One declared file of a test: its name in `files`, its path in the tree, and its content (None when no file is there)."""

    name: str
    path: str
    content: bytes | None


@dataclass(frozen=True)
class Program:
    """Everything a reading depends on besides the readers' code. A fact the reading needs is a field here, and the key of the
    store is made of every field."""

    path: str
    text: str
    source_format: str
    header_end: int
    flag_line: int | None  # the header line of the `flag` field, None for a test that is not flagged
    accept: tuple[str, ...]
    requires: tuple[str, ...]
    in_suite: bool
    files: tuple[Declared, ...]
    #: The declared files that are compiled on their own (§3.1 `compilations`, `build`, `servers`), in the test's reference format.
    units: tuple[str, ...] = ()
    #: The file fed to the program's run (§3.1 `stdin`).
    stdin: Declared | None = None

    def key(self) -> bytes:
        """The digest of every field, in an encoding that writes no two programs alike (JSON)."""
        def digest(f: Declared | None) -> list[str | None] | None:
            return f and [f.name, f.path, None if f.content is None else hashlib.sha256(f.content).hexdigest()]
        facts = {**vars(self), "files": [digest(f) for f in self.files], "stdin": digest(self.stdin)}
        return hashlib.sha256(json.dumps(facts, sort_keys=True).encode("ascii")).digest()


@dataclass
class Reading:
    """What the text of a program states. The fields are `generate.Case`'s of the same names."""

    refusals: list[tuple[str, int, str]] = field(default_factory=list)
    #: The lines of the program marked `<<` (§3.2), those of each library text it copies, by its name in `files`, and the lines of the
    #: COPY statements that bring those in, by the text each stands in ("" for the program); the number of entries and statements the
    #: marked lines are part of, and the archaic and obsolete elements the site holds, by edition (`marked_elements`).
    marked_lines: tuple[int, ...] = ()
    library_marks: dict[str, list[int]] = field(default_factory=dict)
    copied_at: dict[str, list[int]] = field(default_factory=dict)
    marked_entries: int = 0
    marked_elements: dict[str, list[str]] = field(default_factory=dict)
    words: list[str] = field(default_factory=list)
    defined: list[str] = field(default_factory=list)
    stream: str = ""
    written: str = ""
    comparison: str = requires.EXACT
    #: The optional and processor-dependent elements the program uses, at any edition (`requires.uses`).
    uses: list[str] = field(default_factory=list)
    #: Each declared file that holds a placeholder (implementor_names.py), by its name: how it is read (`fixed`, `free` or
    #: `implementor_names.DATA`), then the placeholders.
    placeholders_in: dict[str, list[str]] = field(default_factory=dict)
    observes_at: tuple[str, int] | None = None
    device_accept_at: tuple[str, int] | None = None
    #: Where a suite test writes out an operand of a LOCALE or ORDER TABLE clause that is the implementor's (§3.3): the file,
    #: the line and the refusal, which `generate` draws unless its baseline names the test.
    written_out: list[tuple[str, int, str]] = field(default_factory=list)

    def refuse(self, path: str, line: int, message: str) -> None:
        self.refusals.append((path, line, message))


def read(program: Program) -> Reading:
    """The reading of `program`."""
    r = Reading()
    rel = program.path
    tokens = cobol_text.tokenize(cobol_text.read_lines(program.text, _reference_format(program)))
    # COPY of an undeclared copybook (§4). A test that is neither accepted nor flagged is one WiseOwl only refuses
    # (wiseowl/diagnostics/): it never runs, and a library text that is not available can be what it
    # witnesses (ISO 7.2.3.4 GR 2: library-name-1 "names a resource that shall be available to the compiler").
    copies = _all_copies(program, tokens)
    for stmt in copies if program.accept or program.flag_line is not None else ():
        if not any(_names_text(f.name, stmt) for f in program.files):
            where = f"library {stmt.library}" if stmt.library else "the default library"
            r.refuse(stmt.source or rel, stmt.line, f"COPY {stmt.name}: the text is not a declared file of {where} "
                                                    f"(`files` for the default library, `libraries` for a named one, §3.1)")
    # A run-time expectation at 85 (§3.2), in the program or in the library text it copies.
    copied = cobol_text.expand_copies(tokens, lambda name: _library(program, name))
    _site(program, tokens, copies, copied, r)
    _placeholders(program, copies, r)
    expanded = cobol_text.apply_replace_statements(copied)
    r.words = sorted({t.upper for t in expanded if t.kind == cobol_text.WORD and any(ch.isalpha() for ch in t.text)})
    r.defined = sorted(cobol.defined_names(expanded))
    r.stream = reach.stream(expanded)
    r.written = reach.stream(copied)
    r.uses = sorted(requires.uses(r.stream, frozenset(r.defined)))
    observed = cobol.observes_exception(expanded)
    r.observes_at = (observed.source or rel, observed.line) if observed is not None else None
    accepts = cobol.device_accepts(expanded)
    r.device_accept_at = (accepts[0].source or rel, accepts[0].line) if accepts else None
    r.comparison = requires.comparison(reach.stream(cobol.executed(expanded)))
    if program.accept and r.comparison == requires.RESULT_LINES:
        for display, why in cobol.result_line_issues(expanded):
            r.refuse(display.source or rel, display.line, f"{why} (the test shows a screen, so it is compared by its result lines: "
                                                          f"§3.3, kb/Work PB9019)")
    if program.in_suite:
        _portability(program, copies, expanded, r)
    return r


def _marks(text: str, form: cobol_text.ReferenceFormat, after: int = 0) -> tuple[list[int], set[int], list[tuple[int, str]]]:
    """The lines of `text` past line `after` that are marked, the lines in fixed form, and the lines whose mark marks
    nothing, each with why. `form` is the state the text begins in, and is read on. A free-form line cannot hold a comment after a floating literal
    continuation indicator (§2023:6.4.4.3), so there a mark that is a comment line of its own marks the next line."""
    marks, fixed, wrong = [], set(), []
    lines = text.split("\n")
    for number, raw in enumerate(lines, start=1):
        raw = raw.rstrip("\r")
        in_effect = form.name
        form.directive(raw)
        if in_effect == "fixed":
            fixed.add(number)
        if number <= after:
            continue
        if raw.startswith(FIXED_MARK) if in_effect == "fixed" else FREE_MARK.search(raw):
            if in_effect == "fixed" or not FREE_MARK.fullmatch(raw.strip()):
                marks.append(number)
            elif number < len(lines) and lines[number].strip() and not lines[number].lstrip().startswith("*>"):
                marks.append(number + 1)
            else:
                wrong.append((number, "a mark on a comment line of its own marks the next line, which holds no program text (§3.2)"))
        elif raw.startswith(FIXED_MARK):
            wrong.append((number, "a mark `<<` in columns 1-6 where free form is in effect is program text, which a compiler "
                                  "refuses whatever the test's rule: the line is marked with a closing `*> <<` (§3.2)"))
    return marks, fixed, wrong


def _site(program: Program, tokens: list[cobol_text.Token], copies: list[cobol_text.CopyStatement], copied: list[cobol_text.Token],
          r: Reading) -> None:
    """The site a test marks (§3.2), in its program or in a library text it copies: a flagged test marks its violation, and its
    control can mark the same place (`generate.check_cases`, which knows the other tests, refuses a mark no test asks for, and several
    where one is meant). A mark is spelled as the reference format in effect at its line lets it: columns 1-6 are program text in free
    form, where a compiler refuses the fixed form's mark itself, so the test would pass without its rule. A compiler can report what it
    finds in library text at the line of that text or at the COPY statement that brings it in, so the lines of those statements are
    part of the site."""
    marks, fixed, wrong = _marks(program.text, _reference_format(program), program.header_end)
    refused = [(program.path, *w) for w in wrong]
    r.marked_lines = tuple(marks)
    held: list[dict[str, list[str]]] = []
    marked: set[str] = set()   # the paths of the marked library texts
    for text in _copied_files(program, copies):
        name = next(s.name for s in copies if _library_file(program, s.name) is text)
        content = cobol_text.decode(text.content or b"")
        lib_marks, lib_fixed, wrong = _marks(content, _library_format(program, name))
        refused += [(text.path, *w) for w in wrong]
        if lib_marks:
            r.library_marks[text.name] = lib_marks
            marked.add(text.path)
            r.marked_entries += marked_elements.entries(copied, lib_marks, text.path)
            held.append(marked_elements.holds(cobol_text.read_lines(content, _library_format(program, name)), copied, lib_marks,
                                              lib_fixed, text.path))
    for path, number, why in refused:
        r.refuse(path, number, why)

    def brings_in(statement: cobol_text.CopyStatement, seen: frozenset[str] = frozenset()) -> bool:
        text = _library_file(program, statement.name)
        return text is not None and text.path not in seen and (text.path in marked or any(
            brings_in(s, seen | {text.path}) for s in copies if s.source == text.path))

    names = {f.path: f.name for f in program.files}
    for statement in copies if marked else ():
        if brings_in(statement):
            at = r.copied_at.setdefault("" if statement.source is None else names[statement.source], [])
            if statement.line not in at:
                at.append(statement.line)
    if marks:
        r.marked_entries += marked_elements.entries(tokens, marks)
    if own := [*marks, *r.copied_at.get("", ())]:
        held.append(marked_elements.holds(cobol_text.read_lines(program.text, _reference_format(program)), tokens, own, fixed))
    for of in held:
        for edition, elements in of.items():
            r.marked_elements[edition] = list(dict.fromkeys(r.marked_elements.get(edition, []) + elements))
    if not marks and not marked and program.flag_line is not None:
        how = ("`<<` opening the sequence number area (columns 1-6)" if program.source_format == "fixed"
               else "a closing floating comment `*> <<`")
        r.refuse(program.path, program.flag_line, f"a flagged test marks its violation, with {how}; it marks no line (§3.2)")


def _placeholders(program: Program, copies: list[cobol_text.CopyStatement], r: Reading) -> None:
    """The declared files that hold a placeholder, over which a runner writes the names of the adapter as it does over the program's
    (§3.3): a library text in the reference format it begins in, a separate unit in the test's, any other file as data. The
    substitution keeps every byte it does not replace, so it reads a text whose basic characters are one byte each."""
    texts = {id(f): next(s.name for s in copies if _library_file(program, s.name) is f) for f in _copied_files(program, copies)}
    for f in (*program.files, *((program.stdin,) if program.stdin is not None else ())):
        if f.content is None:
            continue
        wide = f.content.startswith((codecs.BOM_UTF16_LE, codecs.BOM_UTF16_BE, codecs.BOM_UTF32_BE))   # UTF-32 LE begins as UTF-16 LE
        text = cobol_text.decode(f.content) if wide else f.content.decode("latin-1")
        if "SUITE-" not in text.upper():
            continue
        form = (_library_format(program, texts[id(f)]).name if id(f) in texts else program.source_format if f.name in program.units
                else implementor_names.DATA)
        found = implementor_names.written(text, form)
        if found and wide:
            r.refuse(f.path, 1, "a placeholder in a text of UTF-16 or UTF-32, where the harness writes no name over it (§3.3)")
        elif found:
            r.placeholders_in[f.name] = [form, *found]


def _portability(program: Program, copies: list[cobol_text.CopyStatement], expanded: list[cobol_text.Token],
                 r: Reading) -> None:
    """The portability lint (§3.3), for a test the suites carry: on the program text the compiler reads, the test's own and
    every library text it copies. What a run shows and what its results depend on are judged of an accepted test alone: a test that
    no edition accepts runs nowhere, and its control, which does, has the whole lint. The rules about the text itself are judged of both."""
    rel = program.path
    if program.source_format == "fixed":
        texts = [(rel, program.text)] + [t for t in (_library_text(program, n) for n in
                                                     dict.fromkeys(s.name for s in copies)) if t is not None]
        for path, program_text in texts:
            for number in cobol_text.program_text_past_margin(program_text):
                r.refuse(path, number, f"program text past column {cobol_text.FIXED_TEXT_END}: margin R is "
                                       f"implementor-defined (ISO 6.3.1)")
    expanded = cobol.without_directives(expanded)
    accept, runs = program.accept, bool(program.accept)
    for issue in cobol.display_issues(expanded) if runs else ():
        r.refuse(issue.source or rel, issue.line, f"portability lint: DISPLAY {issue.operand}: "
                                                  f"{issue.why} (§3.3; ISO 14.9.11.4 GR 1 makes its device "
                                                  f"form the implementor's)")
    marked_there = {f.path: r.library_marks[f.name] for f in program.files if f.name in r.library_marks}
    # The marked line of a flagged test owes a diagnostic from every implementation, and one without the letter gives it there.
    letters = [i for i in cobol.extended_letter_issues(expanded) if not (
        i.line in (r.marked_lines if (i.source or rel) == rel else marked_there.get(i.source, ())))] if (
        (runs or program.flag_line is not None) and "A.4.6" not in program.requires) else []
    of_a_run = (cobol.storage_issues(expanded) + cobol.collating_issues(expanded) + cobol.initialization_issues(expanded)
                + cobol.occurrence_issues(expanded)) if runs else []
    for issue in (cobol.usage_issues(expanded, accept) + of_a_run + cobol.ordering_issues(expanded, accept, runs)
                  + cobol.system_name_issues(expanded, accept, program.requires)
                  + cobol.relation_of_literals_issues(expanded, accept) + letters):
        r.refuse(issue.source or rel, issue.line, f"portability lint: {issue.operand}: {issue.why} (§3.3)")
    r.written_out = [(issue.source or rel, issue.line, f"portability lint: {issue.operand}: {issue.why} (§3.3)")
                     for issue in cobol.written_out_names(expanded)]


# ── the library texts ────────────────────────────────────────────────────────────────────────────────────────────────

def _names_text(declared: str, stmt: cobol_text.CopyStatement) -> bool:
    """Is the declared file `declared` (a file beside the test, or `<library>/<file>`) the text the COPY statement names: the
    text-name as the file's name or stem, in the library the statement's OF or IN phrase names, or in the default library
    (a file beside the test) when it has none (§1985:XII.2.3 SR1)?"""
    library, _, base = declared.rpartition("/")
    return (library or None) == stmt.library and (base == stmt.name or Path(base).stem == stmt.name)


def _library_text(program: Program, name: str) -> tuple[str, str] | None:
    """The declared library text `name` names: its path relative to
    the tree and its text, or None when no declared file is there."""
    f = _library_file(program, name)
    return None if f is None or f.content is None else (f.path, cobol_text.decode(f.content))


def _library_file(program: Program, name: str) -> Declared | None:
    """The declared file that is the library text `name` (a file of `files`, by its name or its stem)."""
    return next((f for f in program.files if f.name == name or Path(f.name).stem == name), None)


def _copied_files(program: Program, copies: list[cobol_text.CopyStatement]) -> list[Declared]:
    """The declared library texts `copies` name, each once, in the order of the statements."""
    found = (_library_file(program, name) for name in dict.fromkeys(s.name for s in copies))
    return list({id(f): f for f in found if f is not None and f.content is not None}.values())


def _library(program: Program, name: str) -> list[cobol_text.Token] | None:
    found = _library_text(program, name)
    if found is None:
        return None
    path, text = found
    return cobol_text.tokenize(cobol_text.read_lines(text, _library_format(program, name)), path)


def _reference_format(program: Program) -> cobol_text.ReferenceFormat:
    """The reference format the test's text begins in, which reads the library texts it copies."""
    def text_of(name: str) -> str | None:
        found = _library_text(program, name)
        return None if found is None else found[1]
    return cobol_text.ReferenceFormat(program.source_format, text_of)


def _library_format(program: Program, name: str, copying: frozenset[str] = frozenset()) -> cobol_text.ReferenceFormat:
    """The reference format the library text `name` begins in: "the reference format that was in effect for the COPY
    statement that resulted in processing of this library text" (§2002:7.2.18.2 GR3), the first one that names it in the test's
    text or in a library text it copies."""
    texts = [(program.path, program.text, None), *((f.path, cobol_text.decode(f.content), Path(f.name).stem)
                                                   for f in program.files if f.content is not None)]
    for _path, text, own in texts:
        if own == name or own in copying:
            continue
        form = _reference_format(program) if own is None else None
        lines = text.split("\n")
        for number, raw in enumerate(lines, start=1):
            if (m := cobol_text.COPY_NAME.search(raw)) is None or (m.group(1) or m.group(2) or m.group(3)) != name:
                continue
            if form is None:
                form = _library_format(program, own, copying | {name})
            return cobol_text.format_at(text, form, number).at_copy(name)
    return _reference_format(program)


def _all_copies(program: Program, tokens: list[cobol_text.Token]) -> list[cobol_text.CopyStatement]:
    """The COPY statements of the program and, recursively, of the declared library texts it copies."""
    found = list(cobol_text.copy_statements(tokens))
    seen: set[str] = set()
    queue = [s.name for s in found]
    while queue:
        name = queue.pop()
        if name in seen:
            continue
        seen.add(name)
        included = _library(program, name)
        if included is not None:
            nested = cobol_text.copy_statements(included)
            found.extend(nested)
            queue.extend(s.name for s in nested)
    return found


# ── the store ────────────────────────────────────────────────────────────────────────────────────────────────────────

def readers_digest() -> bytes:
    """The digest of the code a reading depends on: the readers' source, and the Python that runs them (its character
    tables decide what a letter is)."""
    h = hashlib.sha256(sys.version.encode("utf-8"))
    for name in READERS:
        h.update(hashlib.sha256((HARNESS / name).read_bytes()).digest())
    return h.digest()


def store_path() -> Path:
    """The host's one store, outside every worktree: the user's cache directory."""
    base = os.environ.get("LOCALAPPDATA") if os.name == "nt" else os.environ.get("XDG_CACHE_HOME")
    return (Path(base) if base else Path.home() / ".cache") / "wiseowl-cobol" / "program-readings.sqlite"


class Store:
    """The readings kept between runs, by key. An unusable store (no permission, a damaged file) is reported on the error
    stream and the programs are read: the store decides how long a run takes, never what it says."""

    #: A reading no run has used for this many days is removed.
    KEPT_DAYS = 14
    #: New readings are written in batches, so processes that read the suite side by side share them.
    BATCH = 500

    def __init__(self, path: Path) -> None:
        self._readers = readers_digest()
        self._today = int(time.time() // 86_400)
        self._new: list[tuple[bytes, bytes, int]] = []
        self._used: list[tuple[int, bytes]] = []
        self.found = self.made = 0
        self._db: sqlite3.Connection | None = None
        try:
            path.parent.mkdir(parents=True, exist_ok=True)
            self._db = sqlite3.connect(path, timeout=60)
            self._db.execute("PRAGMA journal_mode=WAL")
            self._db.execute("PRAGMA synchronous=NORMAL")
            self._db.execute(f"PRAGMA mmap_size={2 ** 31}")   # the keys are digests, so a run reads pages all over the file
            self._db.execute("CREATE TABLE IF NOT EXISTS reading (key BLOB PRIMARY KEY, value BLOB NOT NULL, "
                             "used INTEGER NOT NULL)")
        except (OSError, sqlite3.Error) as e:
            self._unusable(e)

    def reading(self, program: Program) -> Reading:
        """The kept reading of `program`, or a new one."""
        key = hashlib.sha256(self._readers + program.key()).digest()
        kept = self._find(key)
        if kept is not None:
            self.found += 1
            return kept
        self.made += 1
        made = read(program)
        self._new.append((key, zlib.compress(json.dumps(asdict(made)).encode("ascii"), 1), self._today))
        if len(self._new) >= self.BATCH:
            self._write()
        return made

    def _find(self, key: bytes) -> Reading | None:
        if self._db is None:
            return None
        try:
            row = self._db.execute("SELECT value, used FROM reading WHERE key = ?", (key,)).fetchone()
            if row is None:
                return None
            value: dict[str, Any] = json.loads(zlib.decompress(row[0]))
        except (sqlite3.Error, zlib.error, ValueError) as e:
            self._unusable(e)
            return None
        if row[1] != self._today:
            self._used.append((self._today, key))
        value["refusals"] = [tuple(x) for x in value["refusals"]]
        value["marked_lines"] = tuple(value["marked_lines"])
        for at in ("observes_at", "device_accept_at"):
            value[at] = tuple(value[at]) if value[at] is not None else None
        return Reading(**value)

    def _write(self) -> None:
        new, used, self._new, self._used = self._new, self._used, [], []
        if self._db is None or not (new or used):
            return
        try:
            with self._db:
                self._db.executemany("INSERT OR REPLACE INTO reading VALUES (?, ?, ?)", new)
                self._db.executemany("UPDATE reading SET used = ? WHERE key = ?", used)
        except sqlite3.Error as e:
            self._unusable(e)

    def close(self) -> None:
        """Write what is new and remove what no run has used for `KEPT_DAYS`."""
        self._write()
        if self._db is None:
            return
        try:
            if self.made:
                with self._db:
                    self._db.execute("DELETE FROM reading WHERE used < ?", (self._today - self.KEPT_DAYS,))
            self._db.close()
            self._db = None
        except sqlite3.Error as e:
            self._unusable(e)

    def _unusable(self, why: Exception) -> None:
        print(f"the store of program readings is not usable, so every program is read: {why}", file=sys.stderr)
        db, self._db = self._db, None
        if db is not None:
            db.close()
