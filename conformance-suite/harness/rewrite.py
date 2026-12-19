#!/usr/bin/env python3
"""rewrite.py — STAGE 2's SECOND CLEARING TOOL: route each DISPLAY of an unsigned numeric item through a numeric-edited
item, so the portability lint passes it (DESIGN-conformance-suite.md §3.3, §8 Stage 2; kb/Work PB6562, PB6046).

    python conformance-suite/harness/rewrite.py --work DIR [--apply] [--jobs N] [--from FILE] <test.cob> [<test.cob> ...]
        run at the repository root with the built compiler (`dotnet build WiseOwl.Cobol.sln`); DIR is a scratch directory
        OUTSIDE every git tree (the programs run there through scripts/orchestrator/run_probe.py, P16/P17)

WHY. The lint refuses `DISPLAY N` of a numeric item: the standard leaves the form of a numeric item's display to the
implementor (§3.3; ISO 14.9.11.4 GR 1), so a test that displays one witnesses nothing portable. A numeric-edited item's
display form is fixed by its PICTURE, so the rewrite is `MOVE N TO N-E` and `DISPLAY N-E` with `N-E PIC Z..Z9`. The
picture's zero suppression is the ONLY change the output may undergo: leading zeros of a digit run become spaces and
nothing else differs. Each rewritten program is RUN at the editions its test accepts and its output compared with the
test's own `.out` under exactly that rule (`zero_suppressed`); a test that differs is left alone (verdict DIFF), and only a proven one is
written (`--apply`), with its `.out` replaced by the new output; the `portable: unverified` mark stays for clear.py,
which removes it and lets the lint judge the rewritten text.

THE CASES IT REACHES. The items are read by the lint's own data description reader (`cobol_source.editable_items`), so the
rewrite and the lint agree on what a numeric item is. A numeric DISPLAY item that a numeric-edited item shows as the item
shows itself: an unsigned integer (zero suppression; a single position cannot be edited and stay a digit, so a one-digit
item goes through a one-character alphanumeric item, the move of an integer item to an alphanumeric one being legal,
§1985:VI.6.19.4 GR3e, with the digit as the output), a decimal item (the point shown as `.`), an item with a SIGN SEPARATE
clause (`+9999`, `99.9+`: the sign and digits as the item holds them, §1985:VI.5.12.4 GR6c); the items of a communication description entry (§1985:XIV.2.2.4), a 66-level entry renaming one item, the
special registers DEBUG-SUB-n and LINAGE-COUNTER (the digits of the LINAGE integer); and GLOBAL items in a contained
program. Each PROGRAM-ID paragraph to the next is a unit with its own edited items. An operand may be qualified
(`A OF G`, each reference its own edited item, the qualifiers kept in the MOVE) and SUBSCRIPTED (`CNT (1)`, any subscripts
on the one line), a DISPLAY may span lines (it ends at a period, or where the next line begins a statement), a line the
rewrite makes pass column 72 is broken between words, and a unit with no WORKING-STORAGE SECTION is given one. An item
with a BLANK WHEN ZERO clause is numeric edited already (§1985:VI.5.4.4 GR2) and is DISPLAYed as written; moving it to
another numeric-edited item is a move §1985:VI.6.19.4 GR3d forbids. Only a DISPLAY the rewrite changes is moved to a line
of its own; the test's other text keeps its layout, and pseudo-text (`== ... ==`) is never read as statements.
It NEVER GUESSES: a free-form test (it reads and writes fixed form only), a continuation or debugging line inside the DISPLAY, a qualifier written with a separator or across
lines, a subscript that spans lines, a name declared in two forms, a name too long for its edited
item, an edited name the program already uses and a line that cannot be broken are SKIPped with the reason (a DISPLAY with
UPON is left as it is); a signed item whose sign is not separate and any other item it does not recognise is left for the
lint to refuse. Each verdict is one line: `OK`, `SKIP <reason>`, `DIFF` or `FAIL`.
"""
from __future__ import annotations

import argparse
import difflib
import glob
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

EDITIONS = ("85", "2002", "2014", "2023")
HARNESS = Path(__file__).resolve().parent
REPO = HARNESS.parents[1]
sys.path.insert(0, str(HARNESS))
import cobol_source as cobol  # noqa: E402  (this directory's: the data descriptions the lint itself reads)
import cobol_text  # noqa: E402  (this directory's: the reference format, tokens, COPY and REPLACE text)
sys.path.append(str(REPO / "scripts" / "orchestrator"))
import run_probe  # noqa: E402  (the one way a probe runs, and where a checkout's compiler is)
NAME = r"[A-Z0-9][A-Z0-9-]*"
ITEM = re.compile(
    r"^(.{6} +)(\d\d)(\s+)(" + NAME + r")\s+PIC(?:TURE)?\s+(?:IS\s+)?(9+|9\(\d+\))\s*(?:USAGE\s+(?:IS\s+)?DISPLAY\s*)?"
    r"(?:OCCURS\s+\d+(?:\s+TIMES)?\s*)?(?:VALUE\s+(?:IS\s+)?(?:ZEROS?|ZEROES|\d+|\"[^\"]*\"))?\s*\.\s*$", re.I)
VERBS = frozenset("""MOVE DISPLAY ADD SUBTRACT MULTIPLY DIVIDE COMPUTE IF ELSE END-IF PERFORM END-PERFORM INSPECT STOP GO EXIT CALL
OPEN CLOSE READ WRITE REWRITE STRING UNSTRING SET EVALUATE WHEN END-EVALUATE INITIALIZE ACCEPT CONTINUE NEXT SEARCH END-SEARCH
NOT AT ON INVALID END-READ END-WRITE END-CALL END-ADD END-STRING END-UNSTRING SORT RELEASE RETURN DELETE START MERGE ALTER
CANCEL GOBACK END-COMPUTE END-MULTIPLY END-DIVIDE END-SUBTRACT""".split())
LITERAL = re.compile(r"(\"(?:[^\"]|\"\")*\"|'(?:[^']|'')*')")
WORD = re.compile(r"[A-Z][A-Z0-9-]*", re.I)


class Skip(Exception):
    """A program the rewrite does not reach; the message is the reason."""


class ProbeFailed(Exception):
    """A rewritten program that could not be run (a refused run, a compile that failed): the message is run_probe's own
    reason, never a statement about the program's output, which was not observed (kb/Work PB6845)."""


def _body(line: str) -> str:
    return line[7:72] if len(line) > 7 else ""


def _code(line: str) -> bool:
    return len(line) > 7 and line[6] not in "*/"


def _data(lines: list[str]) -> list[cobol_text.Token]:
    """The data division tokens of the source units in `lines`, as the lint reads them."""
    return [t for u in _units(lines) for t in u.data]


def _units(lines: list[str]) -> list[cobol.SourceUnit]:
    return cobol.source_units(cobol_text.tokenize(cobol_text.read_lines("\n".join(lines), "fixed")))


def _procedure(lines: list[str]) -> list[cobol_text.Token]:
    """The procedure division tokens of the source units in `lines`: the statements that may write an item's bytes
    through another description (`cobol_source.data_items`)."""
    return [t for u in _units(lines) for t in u.procedure]


def global_names(lines: list[str]) -> set[str]:
    """The global data-names one source unit's `lines` declare, in any form (`cobol_source.global_names`)."""
    return cobol.global_names(_data(lines))


def _in_comma_mode(lines: list[str]) -> bool:
    return bool(re.search(r"DECIMAL-POINT\s+IS\s+COMMA", "\n".join(_body(x) for x in lines if _code(x)), re.I))


def _comma(item: cobol.EditableItem | None) -> cobol.EditableItem | None:
    """The item with its decimal point as DECIMAL-POINT IS COMMA writes it: `,` is the point and `.` an insertion
    character (§1985:VI.5.9.4 GR8d)."""
    return item if item is None else cobol.EditableItem(item.picture.replace(".", ","), item.is_global)


def numeric_items(lines: list[str]) -> dict[str, cobol.EditableItem | None]:
    """name -> its edited form, of every numeric item of one source unit's `lines` that a numeric-edited item can
    show as the item shows its value, as the lint's own data description reader (`cobol_source.editable_items`) finds it:
    any layout, the items of a communication description entry, a 66-level entry renaming one item. None marks a name
    declared twice in two forms."""
    items = cobol.editable_items(_data(lines), _procedure(lines))
    return {k: _comma(v) for k, v in items.items()} if _in_comma_mode(lines) else items


def data_items(lines: list[str]) -> dict[str, list[cobol.DataItem]]:
    """Every entry of each data-name of one source unit's `lines` with its edited form (`cobol_source.data_items`), so a
    qualified reference (`A OF G`) settles which of several entries of that name it means."""
    found = cobol.data_items(_data(lines), _procedure(lines))
    if not _in_comma_mode(lines):
        return found
    return {k: [cobol.DataItem(i.holders, _comma(i.edited)) for i in v] for k, v in found.items()}


LINAGE = re.compile(r"\bFD\s+(" + NAME + r")\b(?:[^.\"']|\"[^\"]*\"|'[^']*')*?\bLINAGE\s+(?:IS\s+)?(\d+|" + NAME + r")\b",
                    re.I | re.S)


#: The special registers a program names without declaring that a numeric-edited item shows as they show themselves:
#: DEBUG-SUB-1, -2 and -3 are "S9999 SIGN IS LEADING SEPARATE CHARACTER" (§1985:XV.3.2.4 GR10).
SPECIAL_REGISTERS = {f"DEBUG-SUB-{n}": cobol.EditableItem("+9999", False) for n in (1, 2, 3)}


class Numerics:
    """The numeric names of one source unit and the edited item each reference needs: its declared numeric display items,
    the global items of the programs that contain it (`outer`) it does not declare itself, and the special register
    LINAGE-COUNTER, "an unsigned integer whose size is equal to the size of integer-1 or the data item referenced by
    data-name-1 in the LINAGE clause" (§1985:VII.1.3.7) of the file it is qualified by, or of the one file with a
    LINAGE clause when it is not qualified."""

    def __init__(self, lines: list[str], outer: dict[str, cobol.EditableItem | None]) -> None:
        declared = set(cobol.data_classes(_data(lines)))
        # a name the unit declares itself, in any form, hides a containing program's global one: "If the name is
        # declared in program B, the object in program B is the referenced object" (§1985:X.1.3.8.2)
        self.items = {**SPECIAL_REGISTERS, **{n: v for n, v in outer.items() if n not in declared},
                      **numeric_items(lines)}
        self.entries = data_items(lines)
        body = "\n".join(_body(x) for x in lines if _code(x))
        self.linage: dict[str, cobol.EditableItem | None] = {}
        for file_name, size in LINAGE.findall(body):
            digits = len(size) if size.isdigit() else self._integer_digits(size.upper())
            self.linage[file_name.upper()] = (
                cobol.EditableItem(cobol.edited_picture("9" * digits, None, None) or "", False) if digits else None)

    def _integer_digits(self, name: str) -> int | None:
        """The digits of the unsigned integer item `name`, from its edited picture; None for any other."""
        item = self.items.get(name)
        if item is None or not re.fullmatch(r"Z*9|X", item.picture):
            return None
        return len(item.picture)

    def __contains__(self, name: str) -> bool:
        return name in self.items or (name == "LINAGE-COUNTER" and bool(self.linage))

    def item(self, name: str, qualifiers: list[str], at: int) -> cobol.EditableItem | None:
        """The edited form of the reference `name` qualified by `qualifiers`; None when the reference is to an entry no
        edited item shows (`NI OF G2` alphabetic beside a numeric `NI OF G1`), which is left as written; Skip when it is
        not one number of known size."""
        held = self.entries.get(name)
        if held and qualifiers:
            asked = {q.upper() for q in qualifiers}
            forms = {x.edited for x in held if asked <= x.holders}
            if len(forms) == 1:
                return next(iter(forms))
        if name in self.items:
            found = self.items[name]
        elif qualifiers:
            found = self.linage.get(qualifiers[0].upper())
        else:
            sizes = set(self.linage.values())   # unqualified: the nearest container's, the same form when all agree
            found = next(iter(sizes)) if len(sizes) == 1 else None
        if found is None:
            raise Skip(f"{name} at line {at} is not one number of known size")
        return found


def _statement_end(lines: list[str], i: int) -> int:
    """The index of the last line of the DISPLAY that begins at line i."""
    j = i
    while not _body(lines[j]).rstrip().endswith("."):
        nxt = next((k for k in range(j + 1, len(lines)) if _code(lines[k])), None)
        if nxt is None:
            break
        first = re.match(r"\s*([A-Z0-9-]+)", _body(lines[nxt]), re.I)
        if lines[nxt][6] in "-D":
            raise Skip(f"continuation or debugging line {nxt + 1} inside the DISPLAY at {i + 1}")
        if lines[nxt][7] != " " or (first and first.group(1).upper() in VERBS):
            break   # a paragraph or section header (area A) or a statement begins
        j = nxt
    return j


QUALIFIERS = re.compile(r"(?:\s+(?:OF|IN)\s+" + NAME + r")+", re.I)


def _operands(text: str, nums: Numerics, at: int, edited) -> tuple[str, list[tuple[str, str]]]:
    """`text` (one line of a DISPLAY, past its verb) with each numeric operand replaced by its edited item, and the
    moves (source reference, edited item) that needs. A qualified name keeps its qualifiers in the move."""
    parts = LITERAL.split(text)
    moves: list[tuple[str, str]] = []
    depth = 0   # parentheses open before the word: a subscript or reference modification stays as written
    for k in range(0, len(parts), 2):
        s, out, pos, left = parts[k], [], 0, 0   # `left`: where the operands left as written end
        for m in WORD.finditer(s):
            nm = m.group(0).upper()
            if m.start() < max(pos, left) or nm not in nums:
                continue
            if depth + s[:m.start()].count("(") - s[:m.start()].count(")") > 0:
                continue
            before = s[:m.start()].split()
            if before and before[-1].upper() in ("OF", "IN"):
                continue
            after = s[m.end():]
            qualifiers: list[str] = []
            ref, end = nm, m.end()
            q = QUALIFIERS.match(after)
            if q:
                qualifiers = q.group(0).split()[1::2]
                ref = " ".join([nm] + q.group(0).split())
                after = after[q.end():]
                end += q.end()
            if not q and re.match(r"\s*(OF|IN)\b", after, re.I):
                raise Skip(f"qualification of {nm} with a separator or across lines at line {at}")
            sub = re.match(r"\s*\(", after)
            if sub:
                close = after.find(")")
                if close < 0:
                    raise Skip(f"subscript of {nm} spans lines at line {at}")
                inner = after[sub.end():close]
                if ":" in inner:
                    left = end + close + 1   # a reference-modified item of usage display is alphanumeric (§2023:8.4.3.3.4 GR2)
                    continue
                ref += " (" + " ".join(inner.split()) + ")"
                end += close + 1
            item = nums.item(nm, qualifiers, at)
            if item is None:
                left = end
                continue
            name = edited(nm, ref, item)
            moves.append((ref, name))
            out.append(s[pos:m.start()] + name)
            pos = end
        parts[k] = "".join(out) + s[pos:]
        depth += s.count("(") - s.count(")")
    return "".join(parts), moves


def fit(line: str) -> list[str]:
    """`line` (a fixed-form line: sequence area, indicator area, program text) as lines that end by column 72: a line
    that passes it is broken at a space outside a literal, the rest on a line with a blank sequence area, the line's own
    indicator when it is a debugging line's `D` (blank otherwise) and its program text indented four further than the
    line's (a text is separated freely between words, §1985:IV.7.2.2). Skip when it cannot be."""
    out = []
    while len(line) > 72:
        spans = [(m.start(), m.end()) for m in LITERAL.finditer(line)]
        cuts = [i for i in range(72, 11, -1) if line[i] == " " and line[i - 1] != " "
                and not any(a < i < b for a, b in spans)]
        if not cuts or not line[cuts[0]:].strip():
            raise Skip("a line that cannot be broken before column 72")
        cut = cuts[0]
        text = line[7:]
        indent = len(text) - len(text.lstrip())   # the program text's, columns 8 on: never the sequence area's
        out.append(line[:cut].rstrip())
        line = " " * 6 + ("D" if line[6] in "dD" else " ") + " " * (indent + 4) + line[cut:].strip()
    return out + [line]


def _outside_literals(line: str) -> list[tuple[int, str]]:
    """The pieces of a code line's program text (columns 8 to 72) outside its literals, each with its offset in that
    text. A continuation line's first quote continues the literal of the line before (§1985:IV.7.2.2 p2), so its text up
    to the quote that closes that literal is literal too (all of it when none does)."""
    body = _body(line)
    start = 0
    if line[6:7] == "-":
        q = re.search("[\"']", body)
        if q:
            close = body.find(q.group(0), q.end())
            start = close + 1 if close >= 0 else len(body)
    pieces, at = [], start
    for k, part in enumerate(LITERAL.split(body[start:])):
        if k % 2 == 0:
            pieces.append((at, part))
        at += len(part)
    return pieces


def pseudo_text_marks(lines: list[str]) -> list[bool]:
    """For each line, whether it begins inside pseudo-text: the text between a pair of `==` of a REPLACE statement or a
    COPY ... REPLACING phrase (§1985:XII.2.2, XII.3.2), which holds any text words and is never a statement, so no
    DISPLAY in it is rewritten or moved."""
    marks, inside = [], False
    for line in lines:
        marks.append(inside)
        if _code(line):
            for _, piece in _outside_literals(line):
                inside ^= piece.count("==") % 2 == 1
    return marks


def _rewrites(text: str, nums: Numerics) -> bool:
    """Whether the DISPLAY operands in `text` (the statement past its verb) hold a numeric operand the rewrite routes
    through an edited item (`_operands`, the same reach)."""
    try:
        return bool(_operands(text, nums, 0, lambda base, ref, item: base + "-E")[1])
    except Skip:
        return True   # the rewrite meets the same operand and skips the whole test, the split with it


def split_displays(lines: list[str], nums: Numerics) -> tuple[list[str], list[int], list[bool]]:
    """The lines of the PROCEDURE DIVISION with every DISPLAY the rewrite routes (one with a numeric operand, `_rewrites`)
    that follows another statement on its line (`COMPUTE K = 1. DISPLAY K.`) moved to a line of its own at the same
    indent, so the MOVE the rewrite needs can precede it and follow the statements before it; for each line the index of
    the line of `lines` it comes from (so a Skip names the test's own line), and whether it begins inside pseudo-text.
    A text is separated freely between statements (§1985:IV.7.2.2), but the layout is the test's own (`DISPLAY "P1".
    DISPLAY "P2".` may witness a separator, §2023:8.3.5 SR1), so a DISPLAY the rewrite leaves alone stays where it is,
    and so does one in a literal, in pseudo-text, or on a continuation or debugging line."""
    out: list[str] = []
    origin: list[int] = []
    inert: list[bool] = []
    marks = pseudo_text_marks(lines)
    in_procedure = False
    for number, line in enumerate(lines):
        if re.match(r"^.{6} +PROCEDURE\s+DIVISION", line, re.I):
            in_procedure = True
        body = _body(line)
        cut: list[int] = []
        if in_procedure and _code(line) and line[6] not in "-D":
            inside = marks[number]
            for at, piece in _outside_literals(line):
                for m in re.finditer(r"==|(?<![A-Z0-9-])DISPLAY(?![A-Z0-9-])", piece, re.I):
                    if m.group(0) == "==":
                        inside = not inside
                    elif not inside and body[:at + m.start()].strip():
                        cut.append(at + m.start())
            if cut:
                # the last DISPLAY on the line may go on over the lines that follow it, to its end; one the rewrite
                # cannot follow (a continuation line inside it) is moved, and the rewrite then SKIPs it by that reason
                try:
                    rest = "" if body.rstrip().endswith(".") else " ".join(
                        _body(lines[k]) for k in range(number + 1, _statement_end(lines, number) + 1) if _code(lines[k]))
                except Skip:
                    rest = None
                ends = cut[1:] + [len(body)]
                cut = [a for a, b in zip(cut, ends) if (rest is None and b == len(body)) or _rewrites(
                    body[a + len("DISPLAY"):b] + (" " + rest if b == len(body) and rest else ""), nums)]
        if not cut:
            out.append(line)
            origin.append(number)
            inert.append(marks[number])
            continue
        indent = len(body) - len(body.lstrip())
        out.append(line[:7] + body[:cut[0]].rstrip() + line[72:])
        origin.append(number)
        inert.append(marks[number])
        for a, b in zip(cut, cut[1:] + [len(body)]):
            out.append(" " * 7 + " " * indent + body[a:b].rstrip())
            origin.append(number)
            inert.append(False)
    return out, origin, inert


UNIT = re.compile(r"^.{6} +PROGRAM-ID\b", re.I)
SECTION_AFTER_WS = r"^.{6} +((LOCAL-STORAGE|LINKAGE|COMMUNICATION|REPORT|SCREEN)\s+SECTION|PROCEDURE\s+DIVISION)"


def rewrite(text: str, suppress: str = "Z") -> str:
    """The rewritten program; raises Skip with the reason when the rewrite does not reach it. Each source unit (a
    PROGRAM-ID paragraph to the next, a contained program a unit of its own) is rewritten by its own data descriptions
    and gets its own edited items. `suppress` is the character the edited pictures suppress with: `Z`, or `*` for the
    second run that proves each field (`field_suppressed`)."""
    nl = "\r\n" if "\r\n" in text else "\n"
    lines = text.split(nl)
    starts = [k for k, x in enumerate(lines) if _code(x) and UNIT.match(x)]
    if not starts:
        raise Skip("no PROGRAM-ID paragraph")
    out = lines[:starts[0]]
    reached = False
    spans = list(zip(starts, starts[1:] + [len(lines)]))
    ends = [_program_end(lines, a) for a in starts]
    own = [numeric_items(lines[a:b]) for a, b in spans]
    globals_ = [global_names(lines[a:b]) for a, b in spans]
    for k, (a, b) in enumerate(spans):
        # The global names a unit sees are those of the programs that contain it, the units still open at its
        # PROGRAM-ID (their END PROGRAM after it), the nearest container's deciding; a sibling's are not: "A global
        # name may be referenced in the program in which it is declared or in any programs which are directly or
        # indirectly contained within that program" (§1985:X.1.3.8.2). A global name declared in two forms is None, so a
        # reference to it is never guessed; one that is no number at all is left as written.
        outer: dict[str, cobol.EditableItem | None] = {}
        for j in range(k):
            if ends[j] > a:
                for n in globals_[j]:
                    if n in own[j]:
                        outer[n] = own[j][n]   # a number, or None when also declared in another form
                    else:
                        outer.pop(n, None)     # not a number: it hides a farther container's number of that name
        unit = _rewrite_unit(lines[a:b], a, text, suppress, outer)
        reached = reached or unit is not None
        out += unit if unit is not None else lines[a:b]
    if not reached:
        raise Skip("no numeric operand found")
    return nl.join(out)


def _program_end(lines: list[str], start: int) -> int:
    """The index of the END PROGRAM header naming the program whose PROGRAM-ID paragraph is at `start`, or len(lines)
    when there is none (the last program of the text)."""
    head = " ".join(_body(x) for x in lines[start:start + 3] if _code(x))
    m = re.search(r"PROGRAM-ID\s*\.?\s*(" + NAME + ")", head, re.I)
    if m:
        end = re.compile(r"^\s*END\s+PROGRAM\s+" + re.escape(m.group(1)) + r"\s*\.", re.I)
        for k in range(start + 1, len(lines)):
            if _code(lines[k]) and end.match(_body(lines[k])):
                return k
    return len(lines)


def _rewrite_unit(unit: list[str], first: int, text: str, suppress: str,
                  outer: dict[str, cobol.EditableItem | None]) -> list[str] | None:
    """The lines of one source unit, its first the line at index `first` of the text, with each numeric DISPLAY operand
    routed through an edited item; None when the unit DISPLAYs no numeric item."""
    nums = Numerics(unit, outer)
    lines, origin, inert = split_displays(unit, nums)
    names: dict[str, str] = {}      # a reference's normalized text -> its edited item
    used: dict[str, str] = {}       # edited item -> its PICTURE
    counts: dict[str, int] = {}

    def edited(base: str, ref: str, item: cobol.EditableItem) -> str:
        if ref not in names:
            if ref == base:
                name = base + "-E"
            else:
                counts[base] = counts.get(base, 0) + 1
                name = f"{base}-E{counts[base]}"
            if len(name) > 30:
                raise Skip(f"name too long: {name}")
            if re.search(r"(?<![A-Z0-9-])" + re.escape(name) + r"(?![A-Z0-9-])", text, re.I):
                raise Skip(f"edited name {name} already used")
            names[ref] = name
            used[name] = item.picture
        return names[ref]

    out: list[str] = []
    i = 0
    while i < len(lines):
        line = lines[i]
        if _code(line) and line[6] not in "-D" and not inert[i] and re.match(r"\s*DISPLAY\b", _body(line), re.I):
            j = _statement_end(lines, i)
            block = lines[i:j + 1]
            if any("UPON" in _body(x).upper() for x in block if _code(x)):
                out.extend(block)
                i = j + 1
                continue
            moves: list[tuple[str, str]] = []
            new_block = []
            for n, x in enumerate(block):
                if not _code(x):
                    new_block.append(x)
                    continue
                b = _body(x)
                if n == 0:
                    head = re.match(r"(\s*DISPLAY)(.*)", b, re.I | re.S)
                    nb, mv = _operands(head.group(2), nums, first + origin[i] + 1, edited)
                    nb = head.group(1) + nb
                else:
                    nb, mv = _operands(b, nums, first + origin[i + n] + 1, edited)
                moves += mv
                new_block.extend(fit(x[:7] + nb) if mv else [x])
            ind = re.match(r"\s*", _body(line)).group(0)
            done = set()
            for ref, name in moves:
                if name not in done:
                    done.add(name)
                    out.extend(fit(" " * 7 + ind + f"MOVE {ref} TO {name}"))
            out.extend(new_block)
            i = j + 1
            continue
        out.append(line)
        i += 1
    if not used:
        return None
    items = [f"       01  {nm} PIC {picture.replace('Z', suppress)}." for nm, picture in used.items()]
    ws = next((k for k, x in enumerate(out) if _code(x) and re.match(r"^.{6} +WORKING-STORAGE\s+SECTION", x, re.I)),
              None)
    if ws is not None:
        idx = next(k for k, x in enumerate(out) if k > ws and _code(x) and re.match(SECTION_AFTER_WS, x, re.I))
        out[idx:idx] = items
        return out
    # no WORKING-STORAGE SECTION: it follows the FILE SECTION and precedes the sections that come after it
    idx = next((k for k, x in enumerate(out) if _code(x) and re.match(SECTION_AFTER_WS, x, re.I)), None)
    if idx is None:
        raise Skip("no PROCEDURE DIVISION")
    has_data = any(_code(x) and re.match(r"^.{6} +DATA\s+DIVISION", x, re.I) for x in out[:idx])
    out[idx:idx] = ([] if has_data else ["       DATA DIVISION."]) + ["       WORKING-STORAGE SECTION."] + items
    return out


def normalize(s: str) -> str:
    """The suite runner's output rule: LF line ends, trailing spaces of each line and trailing newlines dropped."""
    return "\n".join(x.rstrip() for x in s.replace("\r\n", "\n").split("\n")).rstrip("\n")


def zero_suppressed(old: str, new: str) -> bool:
    """`new` is `old` with leading zeros of digit runs turned to spaces (a zero-suppression picture's one effect) and
    nothing else changed. A line whose width differs (a blank run inserted before a digit) is accepted only when every
    difference is such a run."""
    ol, nl_ = old.split("\n"), new.split("\n")
    if len(ol) != len(nl_):
        return False
    for o, n in zip(ol, nl_):
        if len(o) != len(n):
            ops = difflib.SequenceMatcher(None, o, n, autojunk=False).get_opcodes()
            if all(op == "equal"
                   or (op == "insert" and n[j1:j2].strip() == "" and n[j2:].lstrip()[:1].isdigit())
                   or (op == "replace" and set(o[i1:i2]) == {"0"} and set(n[j1:j2]) == {" "}
                       and j2 < len(n) and n[j2].isdigit())
                   for op, i1, i2, j1, j2 in ops):
                continue
            return False
        for i, (a, b) in enumerate(zip(o, n)):
            if a != b and not (a == "0" and b == " " and i + 1 < len(o) and o[i + 1].isdigit()
                               and (i == 0 or not o[i - 1].isdigit() or n[i - 1] == " ")):
                return False
    return True


def expected_outputs(path: Path, text: str) -> dict[Path, str]:
    """Each expected-output file the test's editions read (`<id>.<edition>.out` where it exists, else `<id>.out`, §3.1,
    generate.py `outputs`), with the first edition that reads it: the program is proved at that edition, so a test whose
    expected output differs by edition has every file proved by its own run. The test is proved at the editions it
    accepts, its earliest first (a test accepted at 2002 alone is never run at 85, which may refuse its language). Skip
    when an expected output varies by a named item (`<id>.<item>=<value>.out`), which this tool does not run."""
    accept = re.search(r"^(?:      )?\*> accept: (?:\[(?P<list>[^\]]*)\]|\{from: *(?P<start>[0-9]+)\})", text, re.M)
    if accept and accept["start"]:       # `{from: <edition>}`: that edition and every later one (§3.5)
        named = list(EDITIONS[EDITIONS.index(accept["start"]):])
    else:
        named = [x.strip() for x in (accept["list"].split(",") if accept else [])]
    editions = sorted({e for e in named if e in EDITIONS}, key=EDITIONS.index) or ["85"]
    for out in path.parent.glob(glob.escape(path.stem) + ".*.out"):
        tail = out.name[len(path.stem) + 1:-len(".out")]
        if tail not in EDITIONS:
            raise Skip(f"an expected output varies by a named item ({out.name})")
    found: dict[Path, str] = {}
    for e in editions:
        per_edition = path.with_name(f"{path.stem}.{e}.out")
        found.setdefault(per_edition if per_edition.is_file() else path.with_suffix(".out"), e)
    return found


def field_suppressed(old: str, new: str, filled: str) -> bool:
    """`new` is `old` with the leading zeros of each edited FIELD turned to spaces, proved by a second run: `filled` is the
    output of the same program with `*` (check protect) for every `Z`, so each suppressed position is marked where it is,
    whether or not a digit precedes it (`0707` from two adjacent fields is `07 7`, which `zero_suppressed` cannot tell from
    a broken digit). The old output holds no `*` of its own, `filled` is it with `*` where a zero went, and `new` is
    `filled` with a space there."""
    return "*" not in old and filled.replace("*", "0") == old and filled.replace("*", " ") == new


def verdict(path: Path, work: Path, run) -> tuple[str, str | None, dict[Path, str] | None]:
    """(the verdict line, the rewritten text, each expected-output file with its new content) for one test.
    `run(program path, std, files beside it, standard input file or None)` returns the program's standard output, or
    raises ProbeFailed with the reason when it could not be run."""
    text = path.read_bytes().decode("utf-8")
    if re.search(r"^(?:      )?\*> source-format: free\b", text, re.M):
        # the rewrite reads and writes fixed form (columns 8 to 72, `fit`), and the probe runner compiles fixed form
        return f"SKIP {path.name}: free-form source, which the rewrite does not read", None, None
    try:
        new = rewrite(text)
        expected = expected_outputs(path, text)
    except Skip as e:
        return f"SKIP {path.name}: {e}", None, None
    declared = re.findall(r"^(?:      )?\*> (servers|build|environment): ", text, re.M)
    if declared:  # the probe runner collects no file, starts no server and sets no variable: a run here would prove nothing
        return f"SKIP {path.name}: declares {declared[0]}, which the probe run does not supply", None, None
    beside = []
    for listed in re.findall(r"^(?:      )?\*> files: \[([^\]]*)\]", text, re.M):
        beside += [path.parent / n.strip() for n in listed.split(",") if n.strip()]
    fed = re.search(r"^(?:      )?\*> stdin: (\S+)", text, re.M)
    stdin = path.parent / fed.group(1) if fed else None
    tmp = work / "rw" / path.name
    tmp.parent.mkdir(parents=True, exist_ok=True)
    tmp.write_bytes(new.encode("utf-8"))
    outs: dict[Path, str] = {}
    try:
        for file, edition in expected.items():
            newout = normalize(run(tmp, edition, beside, stdin))
            oldout = normalize(file.read_bytes().decode("utf-8"))
            if not zero_suppressed(oldout, newout):
                filled = work / "filled" / path.name
                filled.parent.mkdir(parents=True, exist_ok=True)
                filled.write_bytes(rewrite(text, "*").encode("utf-8"))
                if not field_suppressed(oldout, newout, normalize(run(filled, edition, beside, stdin))):
                    return f"DIFF {path.name}: the new output is not the old one under zero suppression", None, None
            outs[file] = newout
    except ProbeFailed as e:
        return f"FAIL {path.name}: {e}", None, None
    return f"OK   {path.name}", new, outs


def probe_runner(work: Path, probe: Path = REPO / "scripts/orchestrator/run_probe.py"):
    """The program runner: `run_probe.py` at this checkout (`probe`), the standard output of THIS run returned, read from
    the run directory run_probe names on its `RUN DIRECTORY:` line (P17: a new directory per run). A run with no such
    line (run_probe REFUSED it, and made no directory) raises ProbeFailed with run_probe's own reason; a run that exited
    non-zero raises it with its status whatever it printed: with no standard output (the program did not compile) the
    compiler's first diagnostic, from the run's `stderr.txt`, and after some (a timeout, exit 124, or a run-time abend)
    the last line it printed, so a truncated run is never compared as the program's output."""
    def run(program: Path, std: str, beside: list[Path], stdin: Path | None) -> str:
        done = subprocess.run([sys.executable, str(probe), "--root", str(work / "runs"), "--std", std, "--tree", str(REPO)]
                              + [a for b in beside for a in ("--with", str(b))]
                              + (["--stdin", str(stdin)] if stdin else []) + [str(program)],
                              capture_output=True, text=True, encoding="utf-8", errors="replace")
        named = re.search(r"^RUN DIRECTORY: (.+?)\s*$", done.stdout, re.M)
        if named is None:
            said = [x.strip() for x in (done.stderr + "\n" + done.stdout).splitlines() if x.strip()]
            raise ProbeFailed(f"run_probe exit {done.returncode} made no run: " + (said[0] if said else "it printed nothing"))
        directory = Path(named.group(1))
        got = _text(directory / "stdout.txt")
        if got is None or (not got and done.returncode != 0):
            said = [x.strip() for x in (_text(directory / "stderr.txt") or "").splitlines() if x.strip()]
            first = next((x for x in said if re.search(r"\berror\b", x, re.I)), said[0] if said else "it printed nothing")
            raise ProbeFailed(f"run_probe exit {done.returncode} left no standard output: {first}")
        if done.returncode != 0:
            last = [x.strip() for x in got.splitlines() if x.strip()]
            raise ProbeFailed(f"run_probe exit {done.returncode} after partial standard output (last line: "
                              f"{last[-1] if last else ''!r})")
        return got
    return run


def _text(path: Path) -> str | None:
    return path.read_bytes().decode("utf-8", "replace") if path.is_file() else None


def apply(path: Path, new: str, outs: dict[Path, str]) -> None:
    """Write the rewritten test and each expected-output file the proof covers, its final newline kept."""
    path.write_bytes(new.encode("utf-8"))
    for out, newout in outs.items():
        had_newline = out.read_bytes().endswith(b"\n")
        out.write_bytes((newout + ("\n" if had_newline else "")).encode("utf-8"))


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("tests", nargs="*", type=Path)
    ap.add_argument("--work", required=True, type=Path, help="a scratch directory outside every git tree")
    ap.add_argument("--apply", action="store_true", help="write each proven rewrite (the test and its .out)")
    ap.add_argument("--from", dest="listing", type=Path, help="a file naming tests, one path a line")
    ap.add_argument("--jobs", type=int, default=4)
    args = ap.parse_args(argv)
    tests = list(args.tests)
    if args.listing:
        tests += [Path(x) for x in args.listing.read_text(encoding="utf-8").split()]
    compiler = run_probe.compiler_of(REPO, "Debug")
    if not compiler.is_file():
        print(f"rewrite: REFUSED: no compiler at {compiler} (build the checkout first: dotnet build WiseOwl.Cobol.sln)",
              file=sys.stderr)
        return 2
    run = probe_runner(args.work)

    def one(p: Path):
        return p, verdict(p, args.work, run)

    with ThreadPoolExecutor(args.jobs) as pool:
        results = list(pool.map(one, tests))
    counts: dict[str, int] = {}
    for p, (line, new, newout) in results:
        print(line)
        counts[line.split()[0]] = counts.get(line.split()[0], 0) + 1
        if args.apply and new is not None:
            apply(p, new, newout)
    print("=== " + ", ".join(f"{k} {v}" for k, v in sorted(counts.items())) + " ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
