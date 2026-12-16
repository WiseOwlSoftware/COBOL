#!/usr/bin/env python3
"""Every coverage point of the catalog can be earned by a legal program (DESIGN-conformance-suite.md section 3.4).

A point no legal program can earn is a catalog error (a figure read into a tree that does not derive what the page prints, a
point named for an event the matcher cannot see), and left in the catalog it keeps the `points` term of the suite's status
above zero for ever, however many tests the content slices write. Two checks, in order:

  `unearnable`  the matcher's: for every point of every format, the text built from the format's tree alone (the shortest on
                which the point's event happens, `Witness`) is a text the matcher credits at that point. A text of tokens is
                not COBOL, so this finds a point the matcher cannot see and proves nothing about a program: it is necessary,
                it is not enough (`<int> OCCURS <int> OCCURS <int> TO <int> DEPENDING <id>` passes it).
  `prove`       the compiler's: a point no accepted test credits has a witness PROGRAM, the witness text written as source and
                set in the shell its row's frame needs (`SHELLS`), which the built `cobol` parses (`cobol points-batch`) and
                the matcher credits at that point. A point whose witness does not parse, or parses and does not credit it, is
                named; so is one whose frame has no shell, for the shell is the next thing to write. A point a test credits is
                earned by that test's program, which `coverage.py --record` and `--verify` measure the same way.

A row whose points no portable program can earn is listed in `ARGUED` with the rule that makes it so. Its points stay owed until a
refuter's UPHELD ruling that cites the rule is stored in `argued-refutations/` (`upheld`); the status line then counts them as
argued and upheld, apart from the owed ones, so the argument is a claim for a refuter and never a way to lower the count.

A witness is the shortest text that carries the event and leaves everything else out: the event's node is written or left out,
repeated twice, or written alone or out of order, and every other portion of the format is left out when the format lets it be and
is written in its shortest form when it does not.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import coverage  # noqa: E402
import formats  # noqa: E402
import points  # noqa: E402
import text_frames  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402  (coverage put scripts/ on the path)

Token = coverage.Token

#: The operand tokens a witness tries, in order, for an operand no other reading names: the first one `coverage.operand_ok` takes.
CANDIDATES: tuple[Token, ...] = (("", "id"), ("", "int"), ("", "str"), ("", "num"), ("dataReference", "ph"), ("literal", "ph"),
                                 ("arithmeticExpression", "ph"), ("condition", "ph"))


#: Operands that are a run of tokens in a program (a reference modifier is `( p : l )`, §1985:IV.4.3.8.4.2).
OPERAND_RUNS: dict[str, tuple[Token, ...]] = {
    "object-view": (("AS", "kw"), ("", "id")), "relational-operator": (("=", "kw"),),
    # the Procedure Division's header, its declaratives' USE sentence, a sentence and a paragraph header (§2002:14.1.1)
    "procedure-division-header": (("PROCEDURE", "kw"), ("DIVISION", "kw")), "use-statement": (("useSentence", "ph"),),
    "sentence": (("sentence", "ph"),),
    "data-qualifier": (("IN", "kw"), ("", "id")), "file-cd-report-qualifier": (("IN", "kw"), ("", "id")),
    "reference-modifier": (("(", "kw"), ("", "int"), (":", "kw"), ("", "int"), (")", "kw")),
    "simple-relational-operator": ((">", "kw"),), "extended-relational-operator": ((">=", "kw"),),
    # the operands of a compiler directive that are text, an expression or a name no user word can be (§2002:7.2)
    ">>compiler-instruction": (("compilerDirective", "ph"),), "exception-name": (("EC-ALL", "kw"),),
    # a pseudo-text operand of COPY and REPLACE, set off by its delimiters (§2002:7.1.3.2 SR3)
    **dict.fromkeys(("==pseudo-text-1==", "==pseudo-text-2==", "==partial-word-1==", "==partial-word-2=="), (("pseudo-text", "ph"),)),
    "text": (("text", "ph"),), "comment-text": (("commentText", "ph"),),
    "constant-conditional-expression": (("constantConditionalExpression", "ph"),),
}


#: The operands that are a whole entry, paragraph or section of a program (a format prints them as one metavariable): the token a
#: witness holds for each, the key of `ENTRY_SOURCE` that gives its source.
ENTRY_STEMS: dict[str, str] = {
    "constant-entry": "constantEntry", "file-description-entry": "fileDescriptionEntry",
    "sort-merge-file-description-entry": "sortMergeDescriptionEntry", "report-description-entry": "reportDescriptionEntry",
    "report-group-description-entry": "reportGroupEntry", "screen-description-entry": "screenDescriptionEntry",
    "communication-description-entry": "communicationDescriptionEntry", "file-control-entry": "fileControlClauseGroup",
    "options-paragraph": "optionsParagraph", "special-names-paragraph": "specialNamesParagraph",
    "source-computer-paragraph": "sourceComputerParagraph", "object-computer-paragraph": "objectComputerParagraph",
    "repository-paragraph": "repositoryParagraph", "file-control-paragraph": "fileControlParagraph",
    "i-o-control-paragraph": "ioControlParagraph", "configuration-section": "configurationSection",
    "input-output-section": "inputOutputSection",
    # the phrases a statement's format names by their own metavariable
    "times-phrase": "timesPhrase", "until-phrase": "untilPhrase", "varying-phrase": "varyingPhrase",
    "tallying-phrase": "tallyingPhrase", "replacing-phrase": "replacingPhrase", "retry-phrase": "retryPhrase",
    "after-before-phrase": "afterBeforePhrase", "locale-phrase": "localePhrase",
}


def operand_token(stem: str) -> Token:
    """One token the matcher takes as the operand `stem`."""
    if stem in coverage.DIVISIONS:
        return (coverage.DIVISIONS[stem], "ph")
    if stem in coverage.STATEMENT_RUN:
        return (coverage.STATEMENT, "ph")
    if stem in ENTRY_STEMS:
        return (ENTRY_STEMS[stem], "ph")
    for tok in CANDIDATES:
        if coverage.operand_ok(stem, tok):
            return tok
    raise points.CatalogError(f"no token the matcher takes as the operand {stem!r}")


def legalize(text: list[Token]) -> list[Token]:
    """A witness text as source needs it: the literal after `ALL` and an operand of `&` is nonnumeric (§2002:8.3.1.2.5 a figurative
    constant `ALL literal`, §2002:8.8.3 a concatenation's operands), as is a COPY statement's text-name or library-name written as a
    literal (§2002:7.1.2.1 prints them as `literal-1` and `literal-2`, which name a text or a library by their content), where the
    matcher takes any literal."""
    out = list(text)
    for at, tok in enumerate(out):
        if tok == ("", "int") and ((at and out[at - 1] in (("ALL", "kw"), ("&", "kw"), ("PROGRAM", "kw"), ("COPY", "kw"), ("OF", "kw"), ("IN", "kw")))
                                    or (at + 1 < len(out) and out[at + 1] == ("&", "kw"))):
            out[at] = ("", "str")
    return out


class Witness:
    """The shortest texts of one format's tree: `minimal` (possibly empty), `nonempty` (at least one token) and, for a point,
    the text carrying its event (`carrying`)."""

    def __init__(self, root: formats.Node, fill: frozenset[int] = frozenset(), lead: bool = False, solid: bool = False) -> None:
        self.root = root
        #: a choice is written with its shortest alternative that holds a token, where the format has one: a choice whose shortest
        #: alternative is empty leaves a clause no program is made of (`PAGE` alone, §2002:13.16.37 needs one of the three forms)
        self.solid = solid
        #: a repeated portion that holds the event is written one time before it as well, in its shortest form: a repeated choice
        #: lets another of its alternatives stand first (§2002:5.2.7, the ellipsis: one or more times)
        self.lead = lead
        self.nodes = points.number(root)
        #: the optional portions (by their number in `nodes`) a text writes, in their shortest form, wherever they are not on the
        #: way to the event: a point whose shortest text is no legal program is tried with portions written the format lets be
        #: left out and a rule of the clause asks for (§2002:5.2.6.4 the notation's brackets only say a portion may be left out)
        self.fill = frozenset(id(self.nodes[i]) for i in fill)
        self._minimal: dict[int, list[Token]] = {}
        self._nonempty: dict[int, list[Token] | None] = {}

    def minimal(self, n: formats.Node) -> list[Token]:
        key = id(n)
        if key not in self._minimal:
            self._minimal[key] = self._shortest(n)
        return self._minimal[key]

    def _shortest(self, n: formats.Node) -> list[Token]:
        k = n.kind
        if k in (formats.OPTIONAL, formats.OPT) and id(n) in self.fill:
            return self.nonempty(n) or []
        if k in (formats.OPTIONAL, formats.OPT):
            return []
        if k == formats.WORD:
            return [("", "int")] if n.text.isdigit() else [(n.text, "kw")]
        if k == formats.OPERAND:
            return list(OPERAND_RUNS.get(n.text) or [operand_token(n.text)])
        if k == formats.SEQ:
            return [t for kid in n.kids for t in self.minimal(kid)]
        if k in (formats.ALT, formats.BAR):
            options = [self.minimal(kid) for kid in n.kids]
            return min([o for o in options if o] if self.solid and any(options) else options, key=len)
        if k == formats.REP:
            return self.minimal(n.kids[0])
        raise AssertionError(k)

    def nonempty(self, n: formats.Node) -> list[Token] | None:
        """The shortest text of `n` with at least one token, or None when `n` derives none."""
        key = id(n)
        if key not in self._nonempty:
            self._nonempty[key] = self._shortest_nonempty(n)
        return self._nonempty[key]

    def _shortest_nonempty(self, n: formats.Node) -> list[Token] | None:
        k = n.kind
        if k == formats.WORD:
            return self.minimal(n)
        if k == formats.OPTIONAL:
            return [(n.text, "kw")]
        if k == formats.OPERAND:
            return self.minimal(n)
        if k in (formats.OPT, formats.REP):
            return self.nonempty(n.kids[0])
        if k in (formats.ALT, formats.BAR):
            options = [w for kid in n.kids if (w := self.nonempty(kid)) is not None]
            return min(options, key=len) if options else None
        if k == formats.SEQ:
            options = []
            for i, kid in enumerate(n.kids):
                if (w := self.nonempty(kid)) is not None:
                    options.append([t for j, other in enumerate(n.kids) for t in (w if j == i else self.minimal(other))])
            return min(options, key=len) if options else None
        raise AssertionError(k)

    # -- the text carrying one event of one node
    def carrying(self, target: formats.Node, event: str) -> list[Token] | None:
        """The shortest text of the whole format on which `event` happens at `target`, or None when the tree has none."""
        return self._through(self.root, target, event)

    def _at(self, n: formats.Node, event: str) -> list[Token] | None:
        """The text of `n` itself on which `event` happens at `n`."""
        if event == "format":
            return self.minimal(n)
        if event == "omit":
            return [] if points.nullable(n) else None
        if event == "written":
            return self.nonempty(n)
        if event == "rep":
            once = self.nonempty(n.kids[0])
            return None if once is None else once + once
        if event == "order":
            if len(n.kids) < 2:
                return None
            first, second = self.nonempty(n.kids[1]), self.nonempty(n.kids[0])
            return None if first is None or second is None else first + second
        if event == "alone":
            return self.nonempty(n)
        raise AssertionError(event)

    def _through(self, n: formats.Node, target: formats.Node, event: str) -> list[Token] | None:
        if n is target:
            return self._at(n, event)
        for i, kid in enumerate(n.kids):
            if not self._contains(kid, target):
                continue
            inner = self._through(kid, target, event)
            if self.lead and n.kind == formats.REP and inner is not None and (first := self.nonempty(kid)) is not None:
                return first + inner
            if inner is None or n.kind != formats.SEQ:
                return inner
            return [t for j, other in enumerate(n.kids) for t in (inner if j == i else self.minimal(other))]
        return None

    @staticmethod
    def _contains(n: formats.Node, target: formats.Node) -> bool:
        return n is target or any(Witness._contains(k, target) for k in n.kids)


def unearnable(catalog: dict) -> list[str]:
    """The points of `catalog` the matcher credits on no witness text, as `<point id>: <why>`; empty when the matcher can see every point."""
    out: list[str] = []
    for row, fmts in catalog["rows"].items():
        for f in fmts:
            root = formats.from_json(f["tree"])
            w = Witness(root)
            for p in f["points"]:
                target = w.nodes[p["node"]]
                text = w.carrying(target, p["event"])
                if text is None:
                    out.append(f"{p['id']}: the format's tree has no text on which the event happens")
                    continue
                m = coverage.Matcher(root, text)
                if not m.credit():
                    out.append(f"{p['id']}: the witness text {' '.join(t[0] or t[1] for t in text)!r} is no text of the format")
                elif (id(target), p["event"]) not in m.events:
                    out.append(f"{p['id']}: the matcher does not credit the event on its witness text "
                               f"{' '.join(t[0] or t[1] for t in text)!r}")
    return out


# -- a witness as a program

#: The rows and the points whose points no portable program can earn, each with the rule that says so: a key is a row id (every point
#: of the row) or a point id (that point alone). What is argued here keeps its points owed until a refuter has ruled UPHELD on each
#: point and the ruling is stored in `argued-refutations/` (`upheld`): the argument alone is a claim and never a way to lower the count.
ARGUED: dict[str, str] = {
    "1985-FMT-VI.6.12.2": "§1985:I.1.5.2.5.5 leaves the ENTER statement to the implementor's option, so whether a program holding "
                          "one is accepted at all is the implementor's choice, and no program of the standard has a result that "
                          "does not depend on it",
    # the PAGE clause's second row prints both of its brackets, and with neither written the clause holds no limit at all
    "2002-FMT-13.12.1/f1/omit:LINE+LINES+COLS": "§2002:13.16.37.2 SR2 requires one of the two integers: a PAGE clause that writes "
                                                 "neither integer-1 with LINE nor integer-2 with COLS is no legal clause",
    "2002-FMT-13.16.37.1/f1/omit:LINE+LINES+COLS": "§2002:13.16.37.2 SR2 requires one of the two integers: a PAGE clause that writes "
                                                    "neither integer-1 with LINE nor integer-2 with COLS is no legal clause",
}

#: The points a legal program earns that the measure cannot show yet, each with why: a point listed here stays owed (the `points`
#: term counts it) and `prove` does not call it a catalog error. An entry whose witness is now shown, or that a test now credits,
#: is refused: the entry is to be deleted.
UNSHOWN: dict[str, str] = {
    "2002-FMT-10.5.1/f1/omit:opnd:program-prototype+function-prototype+program-definition":
        "§2002:10.5.1 prints the compilation group's units as one optional repetition, so source with none is a legal compilation "
        "group; WiseOwl's grammar requires a unit, so no test of it is parsed",
    "2002-FMT-11.1.1/f1/omit:IDENTIFICATION+DIVISION":
        "§2002:11.1.1 prints the IDENTIFICATION DIVISION header in a bracket, so a unit may begin at its first paragraph; WiseOwl "
        "refuses a unit without the header",
    "2002-FMT-11.1.1/f1/written:opnd:options-paragraph":
        "a program-id paragraph and an OPTIONS paragraph are several words each, which the matcher's reading of the division's text takes "
        "for one metavariable only when the paragraph is one word (`FACTORY`, `OBJECT`)",
    "2002-FMT-8.3.1.2.5.1/f7/omit:ALL":
        "§2002:8.3.1.2.5.1 prints ALL in a bracket before symbolic-character-1; the parse reads a symbolic character written without it "
        "as a data reference, which only the binding of the name tells apart",
}

#: The refuters' rulings on argued points: one JSON object per line, `{row, point-id, verdict, citations, reason}`.
REFUTATIONS = HERE.parent / "argued-refutations"
RULE = re.compile(r"§(?:1985|2002):[A-Za-z0-9.]+")


def argued_for(row: str, pid: str) -> str | None:
    """The rule that argues the point `pid` of `row` (its own entry, else its row's), or None."""
    return ARGUED.get(pid) or ARGUED.get(row)


def upheld(data: dict, directory: Path = REFUTATIONS) -> set[str]:
    """The ids of the points of `data` that leave the owed count: a point `ARGUED` argues (by its own id or its row's) whose refuter
    record is UPHELD and cites the rule `ARGUED` gives for it (a citation opens with that rule's `§<edition>:` locator). A record of
    another verdict excludes nothing. A record that names a point `ARGUED` does not argue, a point its row lacks or that is not one
    JSON object fails loudly: a ruling that no longer applies is never read as one that does."""
    owned = {p["id"]: row for row, fmts in data["rows"].items() for f in fmts for p in f["points"]}
    out: set[str] = set()
    for path in sorted(directory.glob("*.jsonl")) if directory.is_dir() else ():
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if not line.strip():
                continue
            where = f"{path.name}:{n}"
            try:
                record = json.loads(line)
                row, pid, verdict, citations = record["row"], record["point-id"], record["verdict"], record["citations"]
            except (ValueError, KeyError, TypeError) as e:
                raise RuntimeError(f"{where}: not a refuter record ({e!r})") from None
            if not row.startswith(f"{data['edition']}-"):
                continue          # a ruling on another edition's row: that edition's catalog reads it
            if owned.get(pid) != row:
                raise RuntimeError(f"{where}: {pid} is no point of {row}")
            argument = argued_for(row, pid)
            if argument is None:
                raise RuntimeError(f"{where}: names {pid}, which reachable.ARGUED does not argue (by its own id or its row {row})")
            rule = RULE.match(argument)
            if verdict == "UPHELD" and rule and any(isinstance(c, str) and c.startswith(rule.group() + " ") for c in citations):
                out.add(pid)
    return out


#: Source for a placeholder token (`coverage.Token` of kind `ph`): the shortest text the grammar reads as that rule.
PLACEHOLDERS = {"dataReference": "Q1", "literal": "1", "arithmeticExpression": "1", "condition": "Q1 = 1", "integerLiteral": "1",
                "integerOperand": "1", "signedIntegerLiteral": "1", "figurativeConstant": "ZERO",
                "functionCall": "FUNCTION CURRENT-DATE", "constantConditionalExpression": "1 = 1", "commentText": "T",
                "text": "CONTINUE", "pseudo-text": "== Q1 ==", text_frames.COMPILER_DIRECTIVE: ">> PAGE", coverage.STATEMENT: "CONTINUE"}

PROCEDURE_SHELL = "IDENTIFICATION DIVISION.\nPROGRAM-ID. WITNESS.\nPROCEDURE DIVISION.\nP1.\n{W}\n.\n"
DATA_SHELL = "IDENTIFICATION DIVISION.\nPROGRAM-ID. WITNESS.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n{W}\n.\n"
EXPRESSION_SHELL = PROCEDURE_SHELL.replace("{W}", "MOVE {W} TO Q1")
SET_SHELL = PROCEDURE_SHELL.replace("{W}", "SET Q1 TO {W}")
DISPLAY_SHELL = PROCEDURE_SHELL.replace("{W}", "DISPLAY {W}")
#: A compiler directive's program: a file for a TURN directive to name, and the statement and the period after the directive set
#: in the columns of both reference formats, for the directive that switches to fixed form (§2002:7.2.18).
DIRECTIVE_SHELL = ("IDENTIFICATION DIVISION.\nPROGRAM-ID. WITNESS.\nENVIRONMENT DIVISION.\nINPUT-OUTPUT SECTION.\nFILE-CONTROL.\n"
                   "SELECT Q1 ASSIGN TO Q2.\nSELECT Q4 ASSIGN TO Q5.\nDATA DIVISION.\nFILE SECTION.\nFD Q1.\n01 Q3 PIC X.\nFD Q4.\n01 Q6 PIC X.\nPROCEDURE DIVISION.\nP1.\n{W}\n"
                   "       CONTINUE\n       .\n")
#: The exception names a TURN witness takes in turn, so a name written twice is two names.
EXCEPTION_NAMES = ("EC-I-O", "EC-I-O-AT-END", "EC-I-O-EOP", "EC-I-O-INVALID-KEY", "EC-I-O-LINAGE")
CONDITION_SHELL = PROCEDURE_SHELL.replace("{W}", "IF {W} CONTINUE END-IF")
#: The program around a witness, by the grammar rule that carries its row (`coverage.frames_of`); a rule named `...Statement`
#: sits in a paragraph of the Procedure Division. A frame with no shell is named by `prove`: the shell is the next thing to write.
_ENV = "IDENTIFICATION DIVISION.\nPROGRAM-ID. WITNESS.\nENVIRONMENT DIVISION.\n"
_DATA = "IDENTIFICATION DIVISION.\nPROGRAM-ID. WITNESS.\nDATA DIVISION.\n"
#: The entry a clause of one is set in: a data description entry of the Working-Storage Section, a file description entry, a
#: report description entry, a report group, a screen item, and the SELECT entry of the File-Control paragraph.
CLAUSE_SHELLS: dict[str, str] = {
    "data": _DATA + "WORKING-STORAGE SECTION.\n01 Q1 {W}\n.\n",
    "file": _DATA + "FILE SECTION.\nFD Q1 {W}\n.\n",
    "report-description": _DATA + "REPORT SECTION.\nRD Q1 {W}\n.\n",
    "report-group": _DATA + "REPORT SECTION.\nRD Q1.\n01 Q2 {W}\n.\n",
    "screen": _DATA + "SCREEN SECTION.\n01 Q1 {W}\n.\n",
    "select": _ENV + "INPUT-OUTPUT SECTION.\nFILE-CONTROL.\nSELECT Q1 ASSIGN TO Q2 {W}\n.\n",
}
#: The clause frames (`coverage.frames_of`) by the entry that carries them.
CLAUSE_FRAMES: dict[str, str] = {
    **dict.fromkeys(("valueClause", "usageClause", "occursClause", "pictureClause", "signClause", "syncClause", "justifiedClause",
                     "blankWhenZeroClause", "externalClause", "globalClause", "redefinesClause", "renamesClause", "typedefClause",
                     "anyLengthClause", "basedClause", "alignedClause", "groupUsageClause", "propertyClause", "typeClause",
                     "sameAsClause", "selectWhenClause", "validateStatusClause", "validateDestinationClause",
                     "validateInvalidClause", "validateClassClause", "validateDefaultClause", "validatePresentWhenClause"), "data"),
    **dict.fromkeys(("blockContainsClause", "recordClause", "linageClause", "codeSetClause", "formatClause", "reportClause"), "file"),
    "reportPageClause": "report-description", "reportTypeClause": "report-group",
    **dict.fromkeys(("reportColumnClause", "reportLineClause", "reportSumClause", "reportControlClause", "reportNextGroupClause",
                     "reportSourceClause", "reportVaryingClause", "reportCodeClause", "reportGroupIndicateClause",
                     "reportPresentWhenClause"), "report-group"),
    **dict.fromkeys(("screenColumnClause", "screenLineClause", "screenEraseClause", "screenForegroundColorClause",
                     "screenBackgroundColorClause", "screenFromClause", "screenBlankClause", "screenFullClause",
                     "screenHighlightClause", "screenAutoClause", "screenLowlightClause", "screenRequiredClause",
                     "screenReverseVideoClause", "screenSecureClause", "screenToClause", "screenUnderlineClause",
                     "screenBellClause", "screenBlinkClause"), "screen"),
    **dict.fromkeys(("fileCollatingSequenceClause", "lockModeClause", "alternateKeyClause", "recordKeyClause", "sharingClause",
                     "accessModeClause", "organizationClause", "paddingCharacterClause", "fileReserveClause",
                     "recordDelimiterClause", "relativeKeyClause", "fileStatusClause"), "select"),
}
_PROG = "IDENTIFICATION DIVISION.\nPROGRAM-ID. WITNESS.\n"
_CONFIG = _ENV + "CONFIGURATION SECTION.\n"
_CLASS = "IDENTIFICATION DIVISION.\nCLASS-ID. Q1.\n"
#: The frames whose node is a whole division, section, paragraph or entry: the shell holds the structure around the node, and a
#: `{HEAD}` that names the paragraph's own header, written unless the witness already begins with that header's first word.
STRUCTURE_SHELLS: dict[str, str] = {
    "screenDescriptionEntry": _DATA + "SCREEN SECTION.\n{W}\n.\n",
    "fileControlClauseGroup": _ENV + "INPUT-OUTPUT SECTION.\nFILE-CONTROL.\n{W}\n.\n",
    "reportGroupEntry": _DATA + "REPORT SECTION.\nRD Q2.\n{W}\n.\n",
    "sortMergeDescriptionEntry": _DATA + "FILE SECTION.\n{W}\n.\n",
    "fileSection": _DATA + "{W}\n.\n",
    "reportSection": _DATA + "{W}\n.\n",
    "screenSection": _DATA + "{W}\n.\n",
    "retryPhrase": PROCEDURE_SHELL.replace("{W}", "READ Q1 {W}"),
    "levelNumber": _DATA + "WORKING-STORAGE SECTION.\n{W} Q1 PIC X\n.\n",
    "predefinedNull": EXPRESSION_SHELL,
    "fileDescriptionEntry": _DATA + "FILE SECTION.\n{W}\n.\n",
    "communicationDescriptionEntry": _DATA + "COMMUNICATION SECTION.\n{W}\n.\n",
    "reportDescriptionEntry": _DATA + "REPORT SECTION.\n{W}\n.\n",
    "specialNamesParagraph": _CONFIG + "{HEAD}{W}\n.\n",
    "objectComputerParagraph": _CONFIG + "{HEAD}{W}\n.\n",
    "sourceComputerParagraph": _CONFIG + "{HEAD}{W}\n.\n",
    "repositoryParagraph": _CONFIG + "{HEAD}{W}\n.\n",
    "procedureDivision": _PROG + "{HEAD}{W}\n.\n",
    "dataDivision": _PROG + "{W}\n.\n",
    "environmentDivision": _PROG + "{W}\n.\n",
    "configurationSection": _ENV + "{W}\n.\n",
    "inputOutputSection": _ENV + "{W}\n.\n",
    "fileControlParagraph": _ENV + "INPUT-OUTPUT SECTION.\n{W}\n.\n",
    "ioControlParagraph": _ENV + "INPUT-OUTPUT SECTION.\n{W}\n.\n",
    "sameClause": _ENV + "INPUT-OUTPUT SECTION.\nI-O-CONTROL.\n{W}\n.\n",
    "workingStorageSection": _DATA + "{W}\n.\n",
    "localStorageSection": _DATA + "{W}\n.\n",
    "linkageSection": _DATA + "{W}\n.\n",
    "programIdParagraph": "IDENTIFICATION DIVISION.\n{W}\n.\n",
    "classIdParagraph": "IDENTIFICATION DIVISION.\n{W}\n.\nEND CLASS Q1.\n",
    "functionIdParagraph": "IDENTIFICATION DIVISION.\n{W}\n.\nEND FUNCTION Q1.\n",
    "factoryParagraph": _CLASS + "{W}\n.\nEND CLASS Q1.\n",
    "objectParagraph": _CLASS + "{W}\n.\nEND CLASS Q1.\n",
    "endProgramHeader": "IDENTIFICATION DIVISION.\n{UNIT-ID}\n{W}\n.\n",
    "optionsParagraph": _PROG + "{W}\n.\n",
    "arithmeticClause": _PROG + "{HEAD}{W}\n.\n",
    "entryConventionClause": _PROG + "{HEAD}{W}\n.\n",
    "identificationDivisionText": _PROG + "{W}\n",
    "compilationGroup": "{W}\n.\n",
    "programUnit": "{W}\n.\n",
    "classDefinition": "{W}\n.\n",
    "interfaceDefinition": "{W}\n.\n",
    "methodDefinition": _CLASS + "FACTORY.\nPROCEDURE DIVISION.\n{W}\n.\nEND FACTORY.\nEND CLASS Q1.\n",
    "selfAndSuper": SET_SHELL, "objectView": SET_SHELL, "dataAddressIdentifier": SET_SHELL,
    "programAddressIdentifier": SET_SHELL, "inlineMethodInvocation": EXPRESSION_SHELL,
    "concatenationExpression": EXPRESSION_SHELL,
}
#: The header a `{HEAD}` shell writes before a witness that does not begin with the header's first word.
HEADS: dict[str, str] = {
    "specialNamesParagraph": "SPECIAL-NAMES. ", "objectComputerParagraph": "OBJECT-COMPUTER. ",
    "sourceComputerParagraph": "SOURCE-COMPUTER. ", "repositoryParagraph": "REPOSITORY. ",
    "procedureDivision": "PROCEDURE DIVISION ", "arithmeticClause": "OPTIONS.\n", "entryConventionClause": "OPTIONS.\n",
}
SHELLS: dict[str, str] = {"dataDescriptionEntry": DATA_SHELL, text_frames.COMPILER_DIRECTIVE: DIRECTIVE_SHELL,
                          text_frames.DEFINED_CONDITION: PROCEDURE_SHELL.replace("{W}", ">> IF {W}\nCONTINUE\n>> END-IF\nCONTINUE"), "primaryCondition": CONDITION_SHELL,
                          "nonNumericLiteral": DISPLAY_SHELL,
                          "figurativeConstant": _CONFIG + "SPECIAL-NAMES.\nSYMBOLIC CHARACTERS Q1 IS 1.\nPROCEDURE DIVISION.\nP1.\nDISPLAY {W}\n.\n",
                          "unaryLogicalExpression": CONDITION_SHELL, "logicalOrExpression": CONDITION_SHELL,
                          "comparisonOperator": PROCEDURE_SHELL.replace("{W}", "IF Q1 {W} Q2 CONTINUE END-IF"), "dataReference": EXPRESSION_SHELL, "functionCall": EXPRESSION_SHELL,
                          "constantEntry": DATA_SHELL, **{f: CLAUSE_SHELLS[k] for f, k in CLAUSE_FRAMES.items()},
                          **STRUCTURE_SHELLS}


class NoShell(Exception):
    """A witness that cannot be set in a program: a frame with no shell, a placeholder with no source."""


#: The words a structure witness ends with a separator period: the header of a division or section, and the first word of a
#: paragraph or entry whose header ends with one.
#: The words after `END` that make it an end marker, which the paragraph or entry before it ends with its period beforehand.
END_MARKERS = frozenset({"PROGRAM", "FUNCTION", "CLASS", "INTERFACE", "FACTORY", "OBJECT", "METHOD", "DECLARATIVES"})
SEPARATED_WORDS = frozenset({"DIVISION", "SECTION", "DECLARATIVES"})
HEADER_WORDS = frozenset({"SPECIAL-NAMES", "OBJECT-COMPUTER", "SOURCE-COMPUTER", "REPOSITORY", "PROGRAM-ID", "CLASS-ID", "FUNCTION-ID",
                          "INTERFACE-ID", "METHOD-ID", "FILE-CONTROL", "I-O-CONTROL", "OPTIONS", "FACTORY", "OBJECT"})
#: The source of an entry a division's or paragraph's format names, each a whole sentence.
ENTRY_SOURCE = {"sentence": "CONTINUE.", "useSentence": "USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.",
                "dataDescriptionEntry": "01 Q3 PIC X.", "fileControlClauseGroup": "SELECT Q3 ASSIGN TO Q4.",
                "reportGroupEntry": "01 Q3 TYPE DETAIL.", "fileDescriptionClauses": "FD Q3.", "fileDescriptionEntry": "FD Q3.",
                "sortMergeDescriptionClauses": "SD Q3.", "sortMergeDescriptionEntry": "SD Q3.", "reportDescriptionClause": "RD Q3.",
                "reportDescriptionEntry": "RD Q3.", "cdClause": "CD Q3 INPUT.", "communicationDescriptionEntry": "CD Q3 INPUT.",
                "constantEntry": "01 Q3 CONSTANT AS 1.", "screenDescriptionEntry": "01 Q3.", "optionsParagraph": "OPTIONS. ARITHMETIC NATIVE.",
                "specialNamesParagraph": "SPECIAL-NAMES.", "sourceComputerParagraph": "SOURCE-COMPUTER.",
                "objectComputerParagraph": "OBJECT-COMPUTER.", "repositoryParagraph": "REPOSITORY.",
                "fileControlParagraph": "FILE-CONTROL.", "ioControlParagraph": "I-O-CONTROL.",
                "configurationSection": "CONFIGURATION SECTION.", "inputOutputSection": "INPUT-OUTPUT SECTION.",
                "environmentDivision": "ENVIRONMENT DIVISION.", "dataDivision": "DATA DIVISION.",
                "procedureDivision": "PROCEDURE DIVISION.",
                "timesPhrase": "1 TIMES", "untilPhrase": "UNTIL Q3 = 1", "varyingPhrase": "VARYING Q3 FROM 1 BY 1 UNTIL Q3 > 1",
                "tallyingPhrase": "Q3 FOR CHARACTERS", "replacingPhrase": "CHARACTERS BY Q3",
                "programUnit": "PROGRAM-ID. Q3. END PROGRAM Q3.", "classDefinition": "CLASS-ID. Q3. END CLASS Q3.",
                "interfaceDefinition": "INTERFACE-ID. Q3. END INTERFACE Q3.", "factoryParagraph": "FACTORY. END FACTORY.",
                "objectParagraph": "OBJECT. END OBJECT.", "methodDefinition": "METHOD-ID. Q3. END METHOD Q3.",
                "retryPhrase": "RETRY FOREVER", "afterBeforePhrase": "BEFORE INITIAL Q3", "localePhrase": "LOCALE"}


def render(tokens: list[Token], structure: bool = False) -> str:
    """The source text of a witness: a reserved word as itself, a user word `Q1`, an integer `1`, a literal `"S"`, a placeholder
    its shortest source (`PLACEHOLDERS`). A `structure` witness (a division, section, paragraph or entry) also writes the
    separator period a header and an entry end with (`SEPARATED_WORDS`, `HEADER_WORDS`, `ENTRY_SOURCE`)."""
    out = []
    for at, (text, kind) in enumerate(tokens):
        if structure and out and not out[-1].endswith(".") and ((kind == "kw" and text == "END" and at and tokens[at + 1:at + 2] and tokens[at + 1][0] in END_MARKERS) or (kind == "ph" and text in ENTRY_SOURCE and not text.endswith("Phrase"))):
            out.append(".")                              # the paragraph or entry before an end marker or a unit ends with its period
        if kind == "kw" and text == ":" and at and tokens[at - 1] == (":", "kw") and out and out[-1] == ":":
            out[-1] = "::"                               # the invocation operator is two contiguous colons (§2002:8.4.2.4)
        elif kind == "kw":
            out.append(text)
            if structure and (text in SEPARATED_WORDS or (text in HEADER_WORDS and (at == 0 or tokens[at - 1] == ("DIVISION", "kw")))):
                out.append(".")
        elif kind == "id":
            out.append(text or "Q1")
            if structure and out[-2:-1] and out[-2].endswith(".") and at + 1 < len(tokens) and (
                    tokens[at + 1] in (("sentence", "ph"), ("END", "kw")) or tokens[at + 1] == ("", "id")):
                out.append(".")                          # a paragraph name, which a section's sentences or its end follow
        elif kind == "int":
            out.append("1")
        elif kind == "num":
            out.append("1.5")
        elif kind == "str":
            out.append('"S"')
        elif text in ENTRY_SOURCE and (structure or text.endswith("Phrase")):
            out.append(ENTRY_SOURCE[text])
        elif text in PLACEHOLDERS:
            out.append(PLACEHOLDERS[text])
        else:
            raise NoShell(f"no source for the placeholder {text!r}")
    return " ".join(out)


def render_literal(tokens: list[Token]) -> str:
    """The source of a literal's witness: the opening word, its characters run together (a digit each, two for a hexadecimal
    byte), the closing delimiter (`coverage.literal_characters` spells the token this way)."""
    out = []
    for text, kind in tokens:
        out.append(text.replace("…", "") if kind == "kw" else "41" if out and out[-1] in ('X"', "X'") else "1")
    return "".join(out)


def render_directive(tokens: list[Token]) -> str:
    """The source of a compiler directive's witness: each directive on a line of its own, the program text between the
    directives of a block on lines of their own (§2002:7.2: a directive begins its line)."""
    lines: list[str] = []
    for at, tok in enumerate(tokens):
        before = tokens[at - 1] if at else ("", "")
        value = tok == ("", "id") and not (before[0] in ("DEFINE", "EC-ALL", ">>CALL-CONVENTION") or
                                           (before == ("", "id") and at > 1 and tokens[at - 2][0] == "EC-ALL"))
        piece = "1" if value else render([tok])
        if tok == ("", "id") and before == ("", "id") and not value:
            piece = "Q4"                              # a second file name is another file
        if tok == ("EC-ALL", "kw"):
            piece = EXCEPTION_NAMES[min(sum(t == ("EC-ALL", "kw") for t in tokens[:at]), len(EXCEPTION_NAMES) - 1)]
        if (tok[1] == "kw" and tok[0].startswith(">>")) or tok == ("text", "ph") or not lines:
            lines.append(piece)
        else:
            lines[-1] += " " + piece
    return "\n".join(lines)


def program(frames: list[str], tokens: list[Token], lead: str = "", tail: str = "") -> str:
    """The witness `tokens`, between `lead` and `tail`, set in the shell of the first of `frames` that has one."""
    for frame in frames:
        shell = SHELLS.get(frame) or (PROCEDURE_SHELL if frame.endswith("Statement") else None)
        if shell is not None:
            body = (render_literal(tokens) if frame in coverage.LITERAL_FRAMES else
                    render_directive(tokens) if frame == text_frames.COMPILER_DIRECTIVE else render(tokens, frame in STRUCTURE_SHELLS))
            text = " ".join(part for part in (lead, body.rstrip(" .") if tail.startswith(".") else body, tail) if part).rstrip(".").rstrip()
            head = HEADS.get(frame, "")
            if head and text.split(" ", 1)[0] == head.split()[0].rstrip("."):
                head = ""
            unit = "FUNCTION-ID. Q1." if text.startswith("END FUNCTION") else "PROGRAM-ID. Q1."
            return shell.replace("{HEAD}", head).replace("{UNIT-ID}", unit).replace("{W}", text)
    raise NoShell(f"no shell for the frame(s) {', '.join(frames)}: add one to reachable.SHELLS")


#: What separates a point's id from the number of an alternative witness in its name.
ALT = " alternative "


def alternatives(w: Witness, target: formats.Node) -> list[frozenset[int]]:
    """The sets of optional portions a retry writes beside the point's event: each portion off the way to the event alone, then
    all of them (`Witness.fill`)."""
    optional = [i for i, n in enumerate(w.nodes) if n.kind in (formats.OPT, formats.OPTIONAL)
                and not Witness._contains(n, target) and not Witness._contains(target, n)]
    # the portions inside a pair of choice indicators are written together too: its items stand in any order, and an optional word
    # (`FOR`, `IS`) between them is what keeps one item's text from running into the next (§2002:5.1.5.3)
    inside = [i for i, n in enumerate(w.nodes) if n.kind in (formats.OPT, formats.OPTIONAL) and n is not target
              and Witness._contains(target, n)] if target.kind == formats.BAR else []
    return ([frozenset({i}) for i in optional] + ([frozenset(optional)] if len(optional) > 1 else [])
            + ([frozenset(inside)] if inside else []))


def lead_and_tail(section: str, number: int, frames: list[str], default: tuple[str, str]) -> tuple[str, str]:
    """The words a format's witness is set between (`coverage.SUBFORMATS`): one pair for the format, or one for each frame that
    carries it, the pair of the first of `frames` the format names."""
    given = coverage.SUBFORMATS.get(section, {}).get(number, default)
    if isinstance(given, dict):
        return next(given[f] for f in frames if f in given)
    return given


def witnesses(cat: "coverage.Catalog", data: dict, owed: set[str], retry: bool = False
              ) -> tuple[list[tuple[str, list[Token], str]], list[str]]:
    """For each point of `owed` outside what `ARGUED` argues: `(point id, witness text, program)`; and the points that have no
    program, as `<point id>: <why>`. With `retry`, the points are tried again with other portions of the format written
    (`alternatives`): each alternative is an entry named `<point id> alternative <n>`."""
    frames_of_row: dict[str, list[str]] = {}
    for frame, indexes in cat.by_rule.items():
        for k in indexes:
            frames_of_row.setdefault(cat.formats[k][0], []).append(frame)
    made: list[tuple[str, list[Token], str]] = []
    problems: list[str] = []
    for row, fmts in data["rows"].items():
        if row in ARGUED:
            continue
        for f in fmts:
            tree = formats.from_json(f["tree"])
            w = Witness(tree)
            for p in f["points"]:
                if p["id"] not in owed or p["id"] in ARGUED:
                    continue
                if row not in frames_of_row:
                    problems.append(f"{p['id']}: no frame carries the row")
                    continue
                frames = sorted(frames_of_row[row])
                tries = [(p["id"], w, frames)]
                if retry:
                    # each frame that has a shell alone, with the shortest text and with each set of other portions written
                    sets = [frozenset(), *alternatives(w, w.nodes[p["node"]])]
                    tries = [(f"{p['id']}{ALT}{n}", Witness(tree, fill, lead, solid), [frame]) for n, (fill, lead, solid, frame) in
                             enumerate((fill, lead, solid, frame) for fill in sets for lead in (False, True) for solid in (False, True)
                                       for frame in frames)]
                for name, wit, order in tries:
                    text = wit.carrying(wit.nodes[p["node"]], p["event"])
                    if text is None:
                        problems.append(f"{p['id']}: the format's tree has no text on which the event happens")
                        break
                    # a row matched against the head of an entry (`coverage.ENTRY_PREFIX`) is set after the level number it leaves
                    # out, and before the clause that makes an elementary item whole
                    section = row.split("-FMT-", 1)[1]
                    lead, tail = ("1", "PIC X") if coverage.ENTRY_PREFIX.get(section) == 1 else ("", "")
                    lead, tail = lead_and_tail(section, f["format"], order, (lead, tail))
                    try:
                        made.append((name, text, program(order, legalize(text), lead, tail)))
                    except NoShell as e:
                        problems.append(f"{p['id']}: {e}")
                        break
    return made, problems


#: A COPY statement of a witness: its text-name and, after OF or IN, its library-name, each a word or a literal.
COPY_STATEMENT = re.compile(r"\bCOPY\s+(\"[^\"]*\"|[^\s.\"]+)(?:\s+(?:OF|IN)\s+(\"[^\"]*\"|[^\s.\"]+))?")


def write_libraries(source: str, folder: Path) -> None:
    """The library texts the COPY statements of a witness name, beside it (the compiler's search place for a text: `cobol points-batch`
    reads the source's own directory) and, for a text qualified by a library, in the folder of that name (§2002:7.1.2.3 GR2: library-name-1
    names a library that shall be available to the compiler): each holds one sentence, `CONTINUE.`, which a paragraph of the witness takes."""
    for text, library in COPY_STATEMENT.findall(source):
        where = folder / library.strip('"') if library else folder
        where.mkdir(parents=True, exist_ok=True)
        (where / (text.strip('"') + ".cpy")).write_text("CONTINUE.\n", encoding="utf-8", newline="\n")


def _parse_and_credit(cat: "coverage.Catalog", made: list[tuple[str, list[Token], str]], dll: Path, edition: str) -> dict[str, str]:
    """The witnesses of `made` the compiler does not parse, or parses and the matcher does not credit at their point, by name, with
    the reason; a witness named `<point id> alternative <n>` is an alternative of that point."""
    import tempfile
    from types import SimpleNamespace
    why: dict[str, str] = {}
    with tempfile.TemporaryDirectory(prefix="witness-") as tmp:
        cases = []
        for n, (name, text, source) in enumerate(made):
            path = Path(tmp) / f"w{n}.cob"
            path.write_text(source, encoding="utf-8", newline="\n")
            write_libraries(source, Path(tmp))
            cases.append(SimpleNamespace(test_id=name, path=str(path), source_format="free"))
        credited, refused, _ = coverage.parse_credit(cat, cases, dll, edition)
    for name, text, _source in made:
        shown = " ".join(t[0] or t[1] for t in text)
        if name in refused:
            why[name] = f"the witness program ({shown!r}) does not parse"
        elif name.split(ALT)[0] not in credited[name]:
            why[name] = f"the witness program ({shown!r}) parses and does not credit the point"
    return why


def prove(cat: "coverage.Catalog", data: dict, owed: set[str], dll: Path, edition: str) -> list[str]:
    """The points of `owed` (no test credits them) whose witness program the built `dll` does not parse, or parses and the matcher
    does not credit at that point, as `<point id>: <why>`; a point with no program is named too (`witnesses`). A point whose
    shortest text is no program is tried again with other optional portions written (`alternatives`) and is earned when one of
    those programs earns it."""
    made, problems = witnesses(cat, data, owed)
    if made:
        why = _parse_and_credit(cat, made, dll, edition)
        if why:
            retried, _ = witnesses(cat, data, set(why), retry=True)
            again = _parse_and_credit(cat, retried, dll, edition) if retried else {}
            earned = {name.split(ALT)[0] for name, _t, _s in retried if name not in again}
            problems += [f"{name}: {reason}" for name, reason in why.items() if name not in earned]
    # a point `UNSHOWN` lists is not a catalog error while its witness stays unshown; one that is shown, or that a test credits, is
    prefix = f"{points.year_of(edition)}-"
    failing = {line.split(": ", 1)[0] for line in problems}
    stale = [f"{pid}: listed in reachable.UNSHOWN and now shown: delete the entry" for pid in UNSHOWN
             if pid.startswith(prefix) and pid not in failing]
    return [line for line in problems if line.split(": ", 1)[0] not in UNSHOWN] + stale


def main(argv: list[str]) -> int:
    """`reachable.py` alone runs the matcher's check; `reachable.py --prove` also parses a witness program for every point (the
    whole catalog, not only the owed ones) with the built `cobol`, which names every point whose frame has no shell yet.
    `--edition <spelling>` (default 85) names the catalog."""
    edition = argv[argv.index("--edition") + 1] if "--edition" in argv else "85"
    data = points.load(edition)
    bad = unearnable(data)
    if "--prove" in argv:
        cat = coverage.Catalog(data)
        everything = {p["id"] for fm in data["rows"].values() for f in fm for p in f["points"]}
        bad += prove(cat, data, everything, coverage.cobol_dll(None), edition)
    for line in bad:
        print(line)
    n = sum(len(f["points"]) for fm in data["rows"].values() for f in fm)
    print(f"=== REACHABLE {edition}: {'every point of ' + str(n) + ' can be earned' if not bad else str(len(bad)) + ' point(s) of ' + str(n) + ' cannot be earned'} ===")
    return 1 if bad else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
