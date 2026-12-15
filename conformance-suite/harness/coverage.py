#!/usr/bin/env python3
"""Which coverage points the tests accepted at an edition show: WiseOwl's parse of each test, matched to the catalog's
formats (DESIGN-conformance-suite.md section 3.4, decision 8; kb/Work PB6050).

    python conformance-suite/harness/coverage.py --edition 85 --record [--cobol <cobol.dll>]   parse every test accepted at 85
                                                                                              and write wiseowl/points/
    python conformance-suite/harness/coverage.py --edition 85 --check                          the record measures the tests' text?
    python conformance-suite/harness/coverage.py --edition 85 --verify [--cobol <cobol.dll>]   the record is this build's parse?
    python conformance-suite/harness/coverage.py --edition 85                                  the points credited and owed

THE CREDIT. `cobol points-batch` (kb/Work PB6050) prints, per test, the token stream of each parse node of the rules named
here (`frames_of`: the grammar rules whose nodes carry a row's formats): a nested statement is one token, and so is each context of
a rule in `OPERAND_RULES`, so an operand of a format (`identifier-1`) is one token whatever its length. This module matches each
node, whole, against each format of the rows that name its rule (`Matcher`: a chart parse of the node's tokens against the
format's tree, every derivation of the whole node) and credits the points that lie on some derivation: the alternative
taken, the bracket or optional word written or left out, the portion repeated, the format itself. A token is a
keyword's text, so a keyword point is credited only where the keyword is in the text, never from a lexical scan of the source.
No verdict reads this: a grammar defect that credits a wrong point is bounded by `operand_ok`'s map, the drift check below, and a
second compiler's run of the test.

THE RECORD, `wiseowl/points/<test id>.json` (one per test, `{"85": {"points": "3-17,21", "text": ..., "catalog": ...,
"reading": ...}}`: the catalog's point numbers as ranges, and what they were measured from, `inputs_of`: the test's text,
the catalog and the reading, each a digest), is what this module reads at `unmet` and in the report: the credit is a
measurement of the tests as they stand, recorded with `--record` when they, the catalog or the reading change, and both
readers fail loudly on a record that is not. Each test's record names its own inputs, so two changes that record different
tests write different files, and a test recorded under an older catalog or reading is stale by its own record however it
merged.

WHAT EACH CHECK SEES (kb/Work PB6565). `--check` (`unmet`; a gate audit and a landing check, so it needs no build) compares
each record's inputs with its test's text, the catalog and the reading. The reading holds the source of every harness
module the measure is built from (`measure_sources`, from the import statements, stopping at the harness: the catalog's
builders outside it are keyed by the catalog's digest), so a change to the matcher, the formats, the text frames or the
source reader stales every record measured before it. It cannot see the parse, so a compiler change that
alters which points an unchanged test credits (the grammar, the preprocessor, the reserved-word tables) leaves it CURRENT.
No digest of the compiler's source is recorded instead: its hot files (the grammar, the diagnostic catalog) are edited by
most landings, so such a digest would make nearly every compiler change re-record and would conflict in every train that
merges two of them. `--verify` re-parses every test with a built `cobol` and compares the credit with the record, naming
each test whose credit differs; the nightly (`.github/workflows/nightly.yml`, after its solution build) runs it, so a
record a compiler change made stale is red within a day, and `--record` on a built tree fixes it. A point is OWED when no test credits it.

WHAT CARRIES EACH ROW. Every row has a frame: a grammar rule whose node holds its format (`frames_of`), a division or a section
whose nested sections, paragraphs and entries are one token each (`OPERAND_RULES`), a nonnumeric literal's lexer token spelled out
(`LITERAL_FRAMES`), or a statement the preprocessor reads before the parse (`TEXT_FRAMES`, read from the test's text by
`text_frames.py`). A row no frame carries is an error, never a silently owed row, and `--check` also derives a witness text for
every point of every format and refuses a point the matcher cannot credit from it (`reachable.py`).
"""
from __future__ import annotations

import argparse
import ast
import collections
import glob
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
REPO = SUITE.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(REPO / "scripts" / "spec"))
sys.path.append(str(REPO / "scripts"))  # scripts/, for standard_streams
import formats  # noqa: E402
import points  # noqa: E402
import text_frames  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

POINTS_DIR = SUITE / "wiseowl" / "points"
#: A test's record at an edition: the catalog's point numbers it credits, as ranges (`encode`), and what they were measured from
#: (`inputs_of`): the test's text, the catalog and the reading, each a digest.
RECORD_FIELDS = ("points", "text", "catalog", "reading")
GRAMMAR = REPO / "src" / "WiseOwl.Cobol.Frontend" / "Grammar"

# ── what a row's formats are carried by ──────────────────────────────────────────────────────────────────────────────

#: Rows whose rule is not named by `<The X> <STATEMENT|CLAUSE|PARAGRAPH|ENTRY>` in the grammar, by the row's section
#: (the part of its id after the module's numeral): the grammar rules whose nodes carry the row's formats.
FRAME_OVERRIDES: dict[str, list[str]] = {
    "IV.4.3.8.2.2": ["dataReference"], "IV.4.3.8.3.2": ["functionCall"],
    "IV.4.3.8.4.2": ["dataReference", "functionCall"], "IV.4.3.8.5.2": ["dataReference"],
    "IV.5.3.1": ["programUnit"], "VI.2.3.1": ["programUnit"], "VI.2.4.2": ["endProgramHeader"], "VI.5.5.2": ["dataDescriptionEntry"], "VI.5.7.2": ["levelNumber"],
    "VI.5.13.2": ["syncClause"], "VII.2.2.2": ["fileControlParagraph"], "VII.2.3.2": ["fileControlClauseGroup"],
    "VII.2.6.2": ["organizationClause"], "VII.2.7.2": ["paddingCharacterClause"], "VII.2.8.2": ["recordDelimiterClause"],
    "VII.2.9.2": ["fileReserveClause"], "VII.2.10.2": ["ioControlParagraph"], "VII.2.11.2": ["multipleFileClause"],
    "VII.3.9.2": ["valueOfClause"], "VIII.2.3.2": ["fileControlClauseGroup"], "VIII.2.5.2": ["organizationClause"],
    "VIII.2.6.2": ["ioControlParagraph"], "IX.2.3.2": ["fileControlClauseGroup"], "IX.2.5.2": ["alternateKeyClause"],
    "IX.2.6.2": ["organizationClause"], "IX.2.7.2": ["recordKeyClause"], "IX.2.8.2": ["ioControlParagraph"],
    "X.2.3.1": ["programUnit"], "X.2.5.2": ["endProgramHeader"], "X.3.1.2": ["programIdParagraph"],
    "X.4.2.2": ["fileDescriptionEntry"], "X.4.3.2": ["dataDescriptionEntry"], "X.4.4.2": ["reportDescriptionEntry"],
    "X.5.4.2": ["exitStatement"], "X.5.6.2": ["useStatement"], "XI.2.3.2": ["fileControlClauseGroup"],
    "XI.2.4.2": ["ioControlParagraph"], "XI.2.5.2": ["sameClause"], "XI.3.2.2": ["sortMergeDescriptionEntry"],
    "XIII.2.3.2": ["fileControlClauseGroup"], "XIII.2.4.2": ["ioControlParagraph"], "XIII.3.2.2": ["fileDescriptionEntry"],
    "XIII.3.3.2": ["reportClause"], "XIII.3.5.2": ["reportDescriptionEntry"], "XIII.3.6.2": ["reportCodeClause"],
    "XIII.3.7.2": ["reportControlClause"], "XIII.3.8.2": ["reportPageClause"], "XIII.3.9.2": ["reportGroupEntry"],
    "XIII.3.11.2": ["reportColumnClause"], "XIII.3.12.2": ["dataName"], "XIII.3.13.2": ["reportGroupIndicateClause"],
    "XIII.3.14.2": ["levelNumber"], "XIII.3.15.2": ["reportLineClause"], "XIII.3.16.2": ["reportNextGroupClause"],
    "XIII.3.17.2": ["signClause"], "XIII.3.18.2": ["reportSourceClause"], "XIII.3.19.2": ["reportSumClause"],
    "XIII.3.20.2": ["reportTypeClause"], "XIII.3.21.2": ["usageClause"], "XIII.3.22.2": ["valueClause"],
    "XIII.4.8.2": ["useStatement"], "XIII.4.9.2": ["useStatement"], "XIV.3.1.2": ["acceptMessageCountStatement"],
    "XIV.3.5.2": ["communicationReceiveStatement"], "XIV.3.6.2": ["communicationSendStatement"],
    "XV.2.1.2": ["sourceComputerParagraph"], "XV.3.2.2": ["useStatement"], "XVI.2.3.2": ["segmentLimitClause"],
    "VI.6.22.2": ["searchStatement", "searchAllStatement"],
    # a division's format prints its sections, paragraphs and entries; the reading holds each as one token of the division's node
    "IV.6.1.3.1": ["identificationDivisionText"], "VI.3.2.1.1": ["identificationDivisionText"], "VI.3.4.2": ["dateCompiledParagraphText"],
    "IV.6.2.3.1": ["environmentDivision"], "IV.6.3.2.2.1": ["dataDivision"], "XVI.3.2.2": ["sectionDefinition"],
    # text the lexer or the preprocessor reads before the parse (`TEXT_FRAMES`, `LITERAL_FRAMES`)
    "IV.4.2.2.2.1.1": ["nonNumericLiteral"], "XII.2.2": ["copyStatement"], "XII.3.2": ["replaceStatement"],
    "VIII.2.4.2": ["fileControlClauseGroup"], "VI.5.10.2": ["dataDescriptionEntry"],
    # the 2002 rows (`2002-FMT-<clause>`) whose grammar rule is not their subject's name in camel case: the file-control and
    # I-O-CONTROL clauses, the screen, report and validate clauses of 13.16 (a clause both a report group and a screen item
    # take names each rule), and the statements the text names by a heading
    "12.3.4.14.1": ["fileReserveClause"], "12.3.4.5.1": ["alternateKeyClause"], "12.3.4.6.1": ["fileCollatingSequenceClause"],
    "12.3.5.1": ["ioControlParagraph"], "13.16.3.1": ["screenAutoClause"], "13.16.4.1": ["screenBackgroundColorClause"],
    "13.16.6.1": ["screenBellClause"], "13.16.7.1": ["screenBlankClause"], "13.16.9.1": ["screenBlinkClause"],
    "13.16.12.1": ["reportCodeClause"], "13.16.14.1": ["reportColumnClause", "screenColumnClause"],
    "13.16.15.1": ["reportControlClause"], "13.16.17.1": ["validateDestinationClause"], "13.16.19.1": ["screenEraseClause"],
    "13.16.21.1": ["screenForegroundColorClause"], "13.16.23.1": ["screenFromClause"], "13.16.24.1": ["screenFullClause"],
    "13.16.26.1": ["reportGroupIndicateClause"], "13.16.28.1": ["screenHighlightClause"], "13.16.29.1": ["validateInvalidClause"],
    "13.16.33.1": ["reportLineClause", "screenLineClause"], "13.16.34.1": ["screenLowlightClause"],
    "13.16.35.1": ["reportNextGroupClause"], "13.16.37.1": ["reportPageClause"], "13.16.45.1": ["screenRequiredClause"],
    "13.16.46.1": ["screenReverseVideoClause"], "13.16.48.1": ["screenSecureClause"], "13.16.51.1": ["reportSourceClause"],
    "13.16.52.1": ["reportSumClause"], "13.16.55.1": ["typeClause", "reportTypeClause"], "13.16.53.1": ["syncClause"], "13.16.54.1": ["screenToClause"],
    "13.16.57.1": ["screenUnderlineClause"], "13.16.62.1": ["reportVaryingClause"], "13.16.31.1": ["levelNumber"],
    "13.4.1": ["workingStorageSection"], "13.5.1": ["localStorageSection"], "13.6.1": ["linkageSection"],
    "12.2.1": ["configurationSection"], "12.3.1": ["inputOutputSection"], "12.1.1": ["environmentDivision"],
    "11.1.1": ["identificationDivisionText"], "13.1.1": ["dataDivision"], "14.1.1": ["procedureDivision", "factoryParagraph"],
    "14.8.46.1": ["validateFacilityStatement"], "8.8.3.1": ["concatenationExpression"], "8.4.2.8.1": ["selfAndSuper", "dataReference"],
    "8.4.2.7.1": ["predefinedNull"], "13.9.1": ["constantEntry", "dataDescriptionEntry"],
    "8.4.1.1.1": ["dataReference"],
    "8.4.1.2.1": ["dataReference"],
    "8.4.2.1.1": ["dataReference", "functionCall", "objectView", "inlineMethodInvocation", "selfAndSuper", "predefinedNull", "dataAddressIdentifier", "programAddressIdentifier"],
    "8.4.2.10.1": ["predefinedNull"],
    "8.4.2.11.1": ["dataAddressIdentifier"],
    "8.4.2.12.1": ["programAddressIdentifier"],
    "8.4.2.13.1": ["dataReference"],
    "8.4.2.14.1": ["dataReference"],
    "8.4.2.2.1": ["functionCall", "dataReference"],
    "8.4.2.3.1": ["dataReference"],
    "8.4.2.4.1": ["inlineMethodInvocation"],
    "8.4.2.5.1": ["objectView"],
    "8.4.2.6.1": ["dataReference"],
    "8.4.2.9.1": ["dataReference"],
    "8.4.3.1": ["dataReference"],
    "A.2.5.1": ["communicationReceiveStatement"],
    "A.2.6.1": ["communicationSendStatement"],
    "7.1.2.1": ["copyStatement"],
    "7.1.3.1": ["replaceStatement"],
    "13.3.1": ["fileSection"],
    "13.3.5.1": ["sortMergeDescriptionEntry"],
    "13.7.1": ["reportSection"],
    "13.8.1": ["screenSection"],
    "13.13.1": ["reportGroupEntry"],
    "12.3.4.1": ["fileControlClauseGroup"],
    "13.16.11.1": ["validateClassClause"],
    "13.16.16.1": ["validateDefaultClause"],
    "13.16.39.1": ["reportPresentWhenClause", "validatePresentWhenClause"],
    "10.5.1": ["compilationGroup", "programUnit", "classDefinition", "interfaceDefinition", "factoryParagraph", "objectParagraph",
               "methodDefinition"],
    "11.5.1": ["interfaceDefinition"], "11.6.1": ["methodDefinition"],
    "14.6.8.1": ["retryPhrase"], "14.8.34.1": ["searchStatement", "searchAllStatement"],
    "7.2.7.3.1": ["definedConditionText"],
    "7.2.1": ["compilerDirective"],
    "7.2.10.1": ["compilerDirective"],
    "7.2.11.1": ["compilerDirective"],
    "7.2.12.1": ["compilerDirective"],
    "7.2.13.1": ["compilerDirective"],
    "7.2.14.1": ["compilerDirective"],
    "7.2.15.1": ["compilerDirective"],
    "7.2.16.1": ["compilerDirective"],
    "7.2.17.1": ["compilerDirective"],
    "7.2.18.1": ["compilerDirective"],
    "7.2.19.1": ["compilerDirective"],
    "7.2.8.1": ["compilerDirective"],
    "7.2.9.1": ["compilerDirective"],
    "8.8.4.1.1.1": ["primaryCondition"], "8.8.4.1.3.1": ["primaryCondition"], "8.8.4.1.4.1": ["primaryCondition"],
    "8.8.4.1.5.1": ["primaryCondition"], "8.8.4.1.6.1": ["primaryCondition"], "8.8.4.1.7.1": ["primaryCondition"],
    "8.8.4.1.2.1": ["unaryLogicalExpression"], "8.7.5.1": ["comparisonOperator"], "8.8.4.2.1.1": ["unaryLogicalExpression"],
    "8.8.4.2.2.1": ["logicalOrExpression"], "8.3.1.2.1.1": ["nonNumericLiteral"], "8.3.1.2.3.1": ["nonNumericLiteral"],
    "8.3.1.2.4.1": ["nonNumericLiteral"], "8.3.1.2.5.1": ["figurativeConstant"], "8.8.4.2.4.1": ["logicalOrExpression"],
}
#: The 2002 rows (by section) whose frame is not written yet: the compilation group and the directives the preprocessor reads, the
#: structure and entry rows that name no one grammar rule, the identifier, literal and condition forms whose operands the matcher's
#: reading of a parse node (`operand_ok`, `OPERAND_RULES`) does not yet take. Each is a row of the catalog that no test can credit
#: until its frame is written, so every point of it is owed and `unframed` counts them: the status line prints that count beside
#: the owed points. A row listed here that `frames_of` resolves otherwise is refused (the entry is to be deleted), and the 1985
#: catalog lists none: a 1985 row no frame carries is an error.
UNFRAMED = frozenset({"10.6.1", "13.16.18.1"})
#: Rows whose clause the grammar holds as clauses of its own beside one another (`ACCESS MODE IS RANDOM` and `RELATIVE KEY IS
#: data-name-1` are two file-control clauses, whatever order a program writes them in): the format is matched against the SELECT
#: entry's tokens, from the format's first word on, as far as it derives (`Catalog.credit`).
WITHIN_ENTRY = {"VIII.2.4.2"}
#: Rows whose format prints the first words of a data description entry before a clause (`level-number {data-name-1 | FILLER}
#: REDEFINES data-name-2`, `{data-name-1 | FILLER}`): the grammar holds the name and the level number in the entry and not in the
#: clause, and a name left out leaves no node of its own, so the format is matched against the entry's tokens from the format's
#: first item on, as far as it derives (`Catalog.prefix`). Each row's value is the tokens the format leaves to the entry's level
#: number before it begins: the `FILLER` clause's format begins after the level number, the REDEFINES clause's with it.
ENTRY_PREFIX = {"VI.5.5.2": 1, "VI.5.10.2": 0, "13.16.42.1": 0}
#: The formats a row prints for a part of a statement, clause or entry (`tallying-phrase`, a `{identifier | literal}` that stands
#: after `BY`): the row's section, then the format's number, to the words of a program before and after the part, which set it in
#: a legal program (`reachable.py`). The format is matched against every run of its frame's tokens (`Catalog.runs`): a program
#: shows the part when some run of its tokens is one the format derives.
SUBFORMATS: dict[str, dict[int, tuple[str, str]]] = {
    "14.8.21.1": {5: ("INSPECT Q9 TALLYING", ""), 6: ("INSPECT Q9 TALLYING Q8 FOR CHARACTERS", ""),
                  7: ("INSPECT Q9 REPLACING", ""), 8: ("INSPECT Q9 REPLACING CHARACTERS BY", "")},
    "14.8.27.1": dict.fromkeys((3, 4, 5), ("PERFORM", "CONTINUE END-PERFORM")),
    "14.8.12.1": {2: ("EVALUATE", "WHEN OTHER CONTINUE END-EVALUATE"), 3: ("EVALUATE Q9 WHEN", "CONTINUE END-EVALUATE"),
                  4: ("EVALUATE Q9 WHEN", "CONTINUE END-EVALUATE")},
    "14.8.19.1": {2: ("INITIALIZE Q9 REPLACING", "")},
    "14.8.26.1": {2: ("OPEN INPUT", "Q1")},
    "14.1.1": {3: ("FACTORY.", "END FACTORY"), 5: ("PROCEDURE DIVISION", "")},
    "12.2.5.1": {2: ("CHARACTER CLASSIFICATION IS", ""), 3: ("CHARACTER CLASSIFICATION IS", "")},
    "12.2.6.1": {2: ("", ""), 3: ("ALPHABET Q1 IS", ""), 4: ("", "")},
    "12.2.7.1": dict.fromkeys(range(2, 8), ("", "")),
    "13.14.1": {2: ("1 Q1 PIC X", "")},
    "13.15.1": {3: ("1 Q1", ""), 4: ("1 Q1", "")},
    "8.4.1.1.1": {9: ("Q1 ", ""), 10: ("Q1 ", "")}, "8.4.1.2.1": {3: ("Q1 (", ")")},
    "11.3.1": {1: ("", ". END FACTORY")}, "11.7.1": {1: ("", ". END OBJECT")},
    "11.5.1": {1: ("", ". END INTERFACE Q2")}, "11.6.1": {1: ("", ". END METHOD Q2")},
}
#: Frames no grammar rule names: what the compiler reads from the text before the parse, the COPY and REPLACE statements a test
#: writes and its Identification Divisions with their comment-entries (`text_frames.py`).
TEXT_FRAMES = text_frames.FRAMES
#: Frames whose node is one lexer token the reader spells out: the characters between a nonnumeric literal's quotation marks.
LITERAL_FRAMES = ("nonNumericLiteral",)
#: A clause or entry row's frames by the module that holds it, for rows that name no rule of their own.
#: (the 1985 inventory names a subject `THE READ STATEMENT`, the 2002 one `READ statement`)
SUBJECT = re.compile(r"^(?:THE )?(.*?) (STATEMENT|CLAUSE|PARAGRAPH|ENTRY)$", re.IGNORECASE)
#: Rows of the intrinsic functions, each one a function call: the 1989 amendment's `1989-FMT-A.2.<n>.2` and the 2002 text's
#: `2002-FMT-15.<n>.1` (one `<NAME> function` clause each).
FUNCTION_ROW = re.compile(r"^(?:198[59]-FMT-A\.2\.\d+\.2|2002-FMT-15\.\d+\.1)$")
#: A row whose name is a rule's name in another spelling or a word the grammar splits.
WORD_FIXUPS = {"I-O-CONTROL": "ioControl", "FILE CONTROL": "fileControl"}


def grammar_rules() -> set[str]:
    rules: set[str] = set()
    for f in glob.glob(str(GRAMMAR / "**" / "*.g4"), recursive=True):
        for line in Path(f).read_text(encoding="utf-8").splitlines():
            if (m := re.match(r"^([a-z][A-Za-z0-9]*)\s*(:|$)", line)):
                rules.add(m.group(1))
    return rules


def camel(words: str) -> str:
    parts = [w for w in re.split(r"[^A-Za-z0-9]+", words.lower()) if w]
    return parts[0] + "".join(w.capitalize() for w in parts[1:])


def frames_of(row_id: str, subject: str, rules: set[str]) -> list[str]:
    """The frames whose nodes carry the row's formats: grammar rules, and the text frames of `TEXT_FRAMES`; raises for a row it
    cannot place, so a row added to the catalog is never silently owed."""
    section = row_id.split("-FMT-", 1)[1]
    if row_id.startswith("2002-") and section in UNFRAMED:
        if section in FRAME_OVERRIDES or FUNCTION_ROW.match(row_id) or ((m := SUBJECT.match(subject)) and
                                                                        camel(m.group(1)) + m.group(2).capitalize() in rules):
            raise points.CatalogError(f"{row_id} is listed in coverage.UNFRAMED and has a frame: delete the entry")
        return []
    if section in FRAME_OVERRIDES:
        out = FRAME_OVERRIDES[section]
    elif FUNCTION_ROW.match(row_id):
        out = ["functionCall"]
    elif (m := SUBJECT.match(subject)) and (cand := camel(m.group(1)) + m.group(2).capitalize()) in rules:
        out = [cand]
    else:
        raise points.CatalogError(f"{row_id} ({subject!r}) has no grammar rule that carries its formats: name it in "
                                  "coverage.FRAME_OVERRIDES")
    missing = [r for r in out if r not in rules and r not in TEXT_FRAMES]
    if missing:
        raise points.CatalogError(f"{row_id}: the grammar has no rule {', '.join(missing)}")
    return out


#: The rules whose contexts inside a node are one token each (an operand of a general format, whatever its length).
OPERAND_RULES = (
    "dataReference", "literal", "figurativeConstant", "arithmeticExpression", "condition", "procedureName", "fileName",
    "mergeFileName", "sortFileName", "dataName", "recordName", "reportName", "cdName", "className", "programName",
    "sectionName", "computerName", "conditionName", "integerOperand", "integerLiteral", "signedIntegerLiteral",
    "functionCall", "identificationDivision", "environmentDivision", "dataDivision", "procedureDivision", "endProgramHeader",
    "programUnit", "nestedProgram", "dataDescriptionEntry", "reportGroupEntry", "fileControlClauseGroup",
    # the paragraphs and sentences a section holds: one token each in its node
    "paragraphDefinition", "sentence",
    # the units a compilation group, a class and an interface hold, and the paragraphs of a class
    "classDefinition", "interfaceDefinition", "methodDefinition", "factoryParagraph", "objectParagraph", "optionsParagraph",
)
#: What a division's node holds as one token each, beside `OPERAND_RULES`: the clauses of a file, sort-merge file, report and
#: communication description entry, so each entry stands as its header, its clauses and the entries that follow its period, which the
#: format of the division prints as `file-description-entry` and the `record-description-entry`s after it.
DIVISION_OPERANDS = OPERAND_RULES + ("fileDescriptionClauses", "sortMergeDescriptionClauses", "reportDescriptionClause", "cdClause", "cdSeriesName")
#: What a WHEN phrase of SEARCH ALL holds token by token: its condition is `data-name-1 {IS EQUAL TO | IS =} operand` or a
#: `condition-name-1`, which the format prints, so the condition is not one placeholder (the SEARCH statement's format 2).
SEARCH_ALL_OPERANDS = tuple(r for r in OPERAND_RULES if r != "condition")
#: The frames read with an operand set of their own, by frame: every other frame is read with `OPERAND_RULES`.
#: What the logical tiers hold token by token: each simple condition (a `primaryCondition`, parenthesized or not) stands as one
#: token, so a connective's operands are the conditions the combined-condition formats print, and an abbreviated relation's
#: operator and object stay words (§2002:8.8.4.2.4 prints them).
CONDITION_OPERANDS = SEARCH_ALL_OPERANDS + ("primaryCondition",)
#: What a unit of a compilation group holds as one token each at 2002: the divisions and what follows them, while its identification
#: division and its end marker stand token by token, since the format of the unit prints their words (§2002:10.5.1: `PROGRAM-ID`,
#: `END PROGRAM`). The 1985 formats of a program print `identification-division` and the end header as one metavariable each.
UNIT_OPERANDS = tuple(r for r in OPERAND_RULES if r not in ("identificationDivision", "endProgramHeader"))
#: What a Procedure Division holds as one token each at 2002: the paragraphs stand as their names and sentences, which the format
#: of the division prints (§2002:14.1.1).
PROCEDURE_OPERANDS = tuple(r for r in OPERAND_RULES if r != "paragraphDefinition")
UNITS = ("programUnit", "classDefinition", "interfaceDefinition", "methodDefinition", "factoryParagraph", "objectParagraph")
OWN_OPERANDS: dict[str, tuple[str, ...]] = {"environmentDivision": DIVISION_OPERANDS, "dataDivision": DIVISION_OPERANDS,
                                           "searchAllStatement": SEARCH_ALL_OPERANDS,
                                           "logicalOrExpression": CONDITION_OPERANDS, "unaryLogicalExpression": CONDITION_OPERANDS}


def own_operands(edition: str) -> dict[str, tuple[str, ...]]:
    """`OWN_OPERANDS` as `edition` reads its frames."""
    return {**OWN_OPERANDS, **dict.fromkeys(UNITS, UNIT_OPERANDS), "procedureDivision": PROCEDURE_OPERANDS} if edition == "2002" else OWN_OPERANDS


DIVISIONS = {"program-prototype": "programUnit", "function-prototype": "programUnit", "program-definition": "programUnit",
             "function-definition": "programUnit", "class-definition": "classDefinition",
             "interface-definition": "interfaceDefinition", "method-definition": "methodDefinition",
             "factory-definition": "factoryParagraph", "instance-definition": "objectParagraph", "options-paragraph": "optionsParagraph",
             "identification-division": "identificationDivision", "environment-division": "environmentDivision",
             "data-division": "dataDivision", "procedure-division": "procedureDivision",
             "end-program-header": "endProgramHeader", "source-program": "nestedProgram",
             "record-description-entry": "dataDescriptionEntry", "77-level-description-entry": "dataDescriptionEntry",
             "report-group-description-entry": "reportGroupEntry", "file-control-entry": "fileControlClauseGroup"}
NAMES = {"dataReference", "dataName", "fileName", "mergeFileName", "sortFileName", "recordName", "reportName", "cdName",
         "className", "programName", "sectionName", "computerName", "conditionName", "procedureName", "functionCall"}
LITERALS = {"literal", "figurativeConstant", "integerLiteral", "signedIntegerLiteral", "integerOperand"}
EXPRESSIONS = {"arithmeticExpression", "dataReference", "functionCall", "integerOperand", "integerLiteral"} | LITERALS
STATEMENT = "<statement>"
#: The figurative constants (§1985:IV.4.2.2.2.3: "Figurative constant values are generated by the compiler"): reserved words standing
#: for a literal.
FIGURATIVES = {"ZERO", "ZEROS", "ZEROES", "SPACE", "SPACES", "HIGH-VALUE", "HIGH-VALUES", "LOW-VALUE", "LOW-VALUES", "QUOTE", "QUOTES",
               "ALL"}
#: The entries a frame's node holds at its end that the format of its row does not print (a record description follows the file
#: description entry's period, a section header's format ends before its sentences and paragraphs): the rules whose placeholders
#: are dropped from the end.
TRAILING_ENTRIES = {"fileDescriptionEntry": ("dataDescriptionEntry",), "sortMergeDescriptionEntry": ("dataDescriptionEntry",),
                    "communicationDescriptionEntry": ("dataDescriptionEntry",),
                    "reportDescriptionEntry": ("reportGroupEntry",), "sectionDefinition": ("sentence", "paragraphDefinition")}
#: Frames whose nodes keep every token of their operands (`cobol points-batch --flat`): a reference shows its subscripts.
FLAT_FRAMES = ("dataReference",)

# A token is `(text, kind)`; kind is `id` (a user word), `int`, `num`, `str`, `kw` (anything else: a reserved word or a mark)
# or `ph` (a context standing as one token: `text` is its rule, or STATEMENT).
Token = tuple[str, str]

#: Stems that match a run of one or more statements, and stems that match any run of tokens (entries the parse holds as text).
STATEMENT_RUN = {"imperative-statement", "statement"}
ANY_RUN = {"comment-entry", "special-names-entry", "source-computer-entry",
           "object-computer-entry", "input-output-control-entry", "file-description-entry", "report-file-description-entry",
           "sort-merge-file-description-entry", "communication-description-entry", "report-description-entry",
           "program-identification-entry", "==pseudo-text-1==", "==pseudo-text-2==", "character-string"}


#: A format that prints a whole phrase or clause of another format as one metavariable (`tallying-phrase-1`, `usage-clause-1`): its
#: operand is the run of tokens the phrase or clause is written in, a run of one token or more.
PHRASE_SUFFIXES = ("-phrase", "-clause")


#: The operands that are a qualifier: the word `IN` or `OF` and the name it qualifies by (§2002:8.4.1.1 formats 9 and 10).
QUALIFIERS = ("data-qualifier", "file-cd-report-qualifier")


def operand_ok(stem: str, tok: Token) -> bool:
    """Whether one token can be an operand named `stem` (a format's metavariable less its number)."""
    text, kind = tok
    if kind == "ph" and text == STATEMENT:
        return False
    if stem == "program-definition":                   # a unit of a compilation group, or one nested in a program
        return tok in (("programUnit", "ph"), ("nestedProgram", "ph"))
    if stem in DIVISIONS:
        return tok == (DIVISIONS[stem], "ph")
    if stem in ("identifier", "data-name", "condition-name", "index-name", "cd-name", "record-name", "report-name",
                "file-name", "procedure-name", "class-name", "program-name", "section-name", "symbolic-character", "text-name",
                "library-name", "routine-name", "function-identifier", "subscript", "argument"):
        if stem in ("program-name", "argument", "subscript", "function-identifier"):
            return kind in ("id", "int", "num", "str") or (kind == "ph" and (text in EXPRESSIONS or text in NAMES))
        return kind == "id" or (kind == "ph" and text in NAMES)
    if stem == "word":                                 # one text word: a user word or a reserved word, never a longer reference
        return kind in ("id", "kw")
    if stem in ("mnemonic-name", "implementor-name", "alphabet-name", "computer-name", "language-name", "function-name",
                "character"):
        return kind in ("id", "kw") or (kind == "ph" and text in NAMES)
    if stem == "literal":
        return kind in ("int", "num", "str") or (kind == "kw" and text in FIGURATIVES) or (kind == "ph" and text in LITERALS)
    if stem in ("integer", "level-number", "segment-number"):
        return kind == "int" or (kind == "ph" and text in ("integerLiteral", "integerOperand", "signedIntegerLiteral"))
    if stem == "condition":
        return kind == "id" or (kind == "ph" and text in ("condition", "primaryCondition"))
    if stem in ("arithmetic-expression", "expression", "reference-modifier", "leftmost-character-position", "length"):
        return kind in ("id", "int", "num") or (kind == "ph" and text in EXPRESSIONS)
    return True                                    # an unlisted stem: any one token (`--report` names them)


class Matcher:
    """A chart parse of a node's tokens against one format's tree: `ends(n, i)` the positions a node can reach from `i`,
    and `credit` the (node, event) pairs that lie on a derivation of the whole text."""

    def __init__(self, root: formats.Node, tokens: list[Token]) -> None:
        self.root, self.t, self.n = root, tokens, len(tokens)
        self.stop = {n.text for n in points.number(root) if n.kind in (formats.WORD, formats.OPTIONAL)}
        self.memo: dict[tuple[int, int], frozenset[int]] = {}
        self.events: set[tuple[int, str]] = set()
        self.seen: set[tuple[int, int, int]] = set()

    # -- the chart
    def ends(self, node: formats.Node, i: int) -> frozenset[int]:
        key = (id(node), i)
        if key in self.memo:
            return self.memo[key]
        self.memo[key] = frozenset()                      # a cycle through an empty portion adds nothing
        out = self._ends(node, i)
        self.memo[key] = out
        return out

    def _ends(self, node: formats.Node, i: int) -> frozenset[int]:
        k, t = node.kind, self.t
        if k == formats.WORD:
            if node.text.isdigit():                        # a level number: any integer, its spelling is no part of a format
                return frozenset({i + 1}) if i < self.n and t[i][1] == "int" else frozenset()
            if node.text.startswith(">>") and node.text != ">>":     # a directive's `>>NAME`: one word or `>>` and the name, as a program spells it
                return frozenset(j for j in ({i + 1} if i < self.n and t[i] == (node.text, "kw") else set()) |
                                 ({i + 2} if i + 1 < self.n and t[i] == (">>", "kw") and t[i + 1] == (node.text[2:], "kw") else set()))
            return frozenset({i + 1}) if i < self.n and t[i][1] in ("kw", "id") and t[i][0] == node.text else frozenset()
        if k == formats.OPTIONAL:
            out = {i}
            if i < self.n and t[i][1] in ("kw", "id") and t[i][0] == node.text:
                out.add(i + 1)
            return frozenset(out)
        if k == formats.OPERAND:
            return self._operand(node, i)
        if k == formats.SEQ:
            pos = {i}
            for c in node.kids:
                pos = {j for p in pos for j in self.ends(c, p)}
                if not pos:
                    break
            return frozenset(pos)
        if k == formats.ALT:
            return frozenset(j for c in node.kids for j in self.ends(c, i))
        if k == formats.OPT:
            return frozenset({i}) | self.ends(node.kids[0], i)
        if k == formats.REP:
            out: set[int] = set()
            frontier = set(self.ends(node.kids[0], i))
            while frontier:
                out |= frontier
                frontier = {j for p in frontier for j in self.ends(node.kids[0], p) if j > p and j not in out}
            return frozenset(out)
        if k == formats.BAR:
            return frozenset(stops[-1] for _, stops in self._bar_chains(node, i))
        raise AssertionError(k)

    def _operand(self, node: formats.Node, i: int) -> frozenset[int]:
        stem = node.text
        if stem in STATEMENT_RUN:
            out, j = set(), i
            while j < self.n and self.t[j] == (STATEMENT, "ph"):
                j += 1
                out.add(j)
            return frozenset(out)
        if stem in ANY_RUN or stem.endswith(PHRASE_SUFFIXES):     # up to the next word the format itself prints
            end = i
            while end < self.n and not (self.t[end][1] == "kw" and self.t[end][0] in self.stop):
                end += 1
            return frozenset(range(i if stem in ANY_RUN else i + 1, end + 1))
        if stem == "reference-modifier":
            return self._reference_modifier(i)
        if stem == "procedure-division-header" and i + 1 < self.n and self.t[i] == ("PROCEDURE", "kw") and self.t[i + 1] == ("DIVISION", "kw"):
            # `PROCEDURE DIVISION [USING ...] [RETURNING ...]`: the words up to the declaratives, the first section or the first sentence
            j = i + 2
            while j < self.n and self.t[j][1] in ("kw", "id", "int") and self.t[j] != ("DECLARATIVES", "kw") and not (
                    self.t[j][1] == "id" and j + 1 < self.n and self.t[j + 1] == ("SECTION", "kw")):
                j += 1
            return frozenset(range(i + 2, j + 1))
        if stem == "procedure-division" and i + 1 < self.n and self.t[i] == ("PROCEDURE", "kw") and self.t[i + 1] == ("DIVISION", "kw"):
            # the Procedure Division of a factory, an object or an interface is held as its words and the methods it holds
            out, j = {i + 2}, i + 2
            while j < self.n and self.t[j] == ("methodDefinition", "ph"):
                j += 1
                out.add(j)
            return frozenset(out)
        if stem == "object-view":                       # `AS [FACTORY [OF]] class-name [ONLY]` or `AS UNIVERSAL`, §2002:8.4.2.5.1
            if not (i + 1 < self.n and self.t[i] == ("AS", "kw")):
                return frozenset()
            end = i + 1
            while end < self.n and not (self.t[end][1] == "kw" and self.t[end][0] in self.stop):
                end += 1
            return frozenset(range(i + 2, end + 1))
        if stem in QUALIFIERS:                          # `{IN | OF} name`: the row's formats 9 and 10 print it, §2002:8.4.1.1
            return frozenset({i + 2}) if (i + 1 < self.n and self.t[i][0] in ("IN", "OF") and self.t[i][1] == "kw"
                                          and operand_ok("data-name", self.t[i + 1])) else frozenset()
        return frozenset({i + 1}) if i < self.n and operand_ok(stem, self.t[i]) else frozenset()

    def _reference_modifier(self, i: int) -> frozenset[int]:
        """A reference modifier (§1985:IV.4.3.8.4.2: `(leftmost-character-position:[length])`) is the parenthesized run that holds a
        colon at its own depth: one operand of a format, whatever the length of the expressions it holds."""
        depth, colon = 0, False
        for j in range(i, self.n):
            tok = self.t[j]
            if j == i and tok != ("(", "kw"):
                break
            if tok == ("(", "kw"):
                depth += 1
            elif tok == (")", "kw"):
                depth -= 1
                if depth == 0:
                    return frozenset({j + 1}) if colon else frozenset()
            elif tok == (":", "kw") and depth == 1:
                colon = True
        return frozenset()

    def _bar_chains(self, node: formats.Node, i: int) -> list[tuple[tuple[int, ...], tuple[int, ...]]]:
        """Every way a pair of choice indicators is written from `i`: the alternatives used, in order, each at most once, and the
        position after each (section 5.2.6.4 of the 2023 text, the notation's: any single alternative alone, or several in any order)."""
        out: list[tuple[tuple[int, ...], tuple[int, ...]]] = []

        def go(used: tuple[int, ...], stops: tuple[int, ...], p: int) -> None:
            for a, alt in enumerate(node.kids):
                if a in used:
                    continue
                for j in self.ends(alt, p):
                    if j > p:
                        out.append(((*used, a), (*stops, j)))
                        go((*used, a), (*stops, j), j)
        go((), (), i)
        return out

    # -- the credit
    def credit(self) -> bool:
        """Mark every event on a derivation of the whole text; False when the format derives none."""
        if self.n not in self.ends(self.root, 0):
            return False
        self.events.add((id(self.root), "format"))
        self._mark(self.root, 0, self.n)
        return True

    def _mark(self, node: formats.Node, i: int, j: int) -> None:
        key = (id(node), i, j)
        if key in self.seen:
            return
        self.seen.add(key)
        k = node.kind
        if k == formats.OPTIONAL:
            self.events.add((id(node), "written" if j > i else "omit"))
        elif k == formats.SEQ:
            self._mark_seq(node.kids, i, j)
        elif k == formats.ALT:
            for c in node.kids:
                if j in self.ends(c, i):
                    self.events.add((id(c), "written" if j > i else "omit"))
                    self._mark(c, i, j)
        elif k == formats.OPT:
            body = node.kids[0]
            if j == i:
                self.events.add((id(node), "omit"))
                if i in self.ends(body, i):                # a bracket left out leaves out what is inside it
                    self._mark(body, i, i)
            elif j in self.ends(body, i):
                if body.kind != formats.ALT:
                    self.events.add((id(node), "written"))
                self._mark(body, i, j)
        elif k == formats.REP:
            self._mark_rep(node, i, j)
        elif k == formats.BAR:
            for used, stops in self._bar_chains(node, i):
                if stops[-1] != j:
                    continue
                if len(used) == 1:
                    self.events.add((id(node.kids[used[0]]), "alone"))
                elif list(used) != sorted(used):
                    self.events.add((id(node), "order"))
                p = i
                for a, q in zip(used, stops):
                    self._mark(node.kids[a], p, q)
                    p = q

    def _mark_seq(self, kids: list[formats.Node], i: int, j: int) -> None:
        fwd = [{i}]
        for c in kids:
            fwd.append({b for a in fwd[-1] for b in self.ends(c, a)})
        back: list[set[int]] = [set() for _ in range(len(kids) + 1)]
        back[len(kids)] = {j}
        for t in range(len(kids) - 1, -1, -1):
            back[t] = {a for a in fwd[t] if any(b in back[t + 1] for b in self.ends(kids[t], a))}
        for t, c in enumerate(kids):
            for a in back[t] & fwd[t]:
                for b in self.ends(c, a) & back[t + 1]:
                    self._mark(c, a, b)

    def _mark_rep(self, node: formats.Node, i: int, j: int) -> None:
        """A portion written one or more times from `i` to `j`: every step on some chain is marked, and the portion is written
        twice when a chain of two or more steps reaches `j`."""
        c = node.kids[0]
        if i == j:
            self._mark(c, i, i)
            return
        edges: dict[int, set[int]] = {}
        stack, seen = [i], {i}
        while stack:
            a = stack.pop()
            for b in self.ends(c, a):
                if b > a:
                    edges.setdefault(a, set()).add(b)
                    if b not in seen:
                        seen.add(b)
                        stack.append(b)
        order = sorted(seen)
        steps: dict[int, set[int]] = {i: {0}}              # position -> the chain lengths (capped at 2) that reach it
        for a in order:
            for b in edges.get(a, ()):
                steps.setdefault(b, set()).update(min(m + 1, 2) for m in steps.get(a, ()))
        if 2 in steps.get(j, ()):
            self.events.add((id(node), "rep"))
        co = {j}
        for a in reversed(order):
            if any(b in co for b in edges.get(a, ())):
                co.add(a)
        for a in order:
            for b in sorted(edges.get(a, ())):
                if a in co and b in co:
                    self._mark(c, a, b)


# ── reading the parse ─────────────────────────────────────────────────────────────────────────────────────────────────

def token_of(text: str, typ: str, keywords: "set[str] | frozenset[str]" = frozenset()) -> Token | None:
    """A token as the matcher sees it; None for the period, which separates sentences and is no token of a format."""
    if typ == "<context>":
        return (text, "ph")
    if text in (".", ","):
        return None                                        # separators: a comma is a space, a period ends a sentence
    if typ == "IDENTIFIER":
        return (text if text in keywords else "", "id")    # a user word's spelling is part of a format only where a format prints it
    if typ == "INTEGERLIT":
        return ("", "int")
    if typ.endswith("LIT"):
        return ("", "num" if typ.startswith(("DECIMAL", "FLOAT", "SIGNED")) else "str")
    return (text, "kw")


#: A literal's lexer token as its prefix, its delimiter and its characters.
LITERAL_TOKEN = re.compile(r"^(X|BX|B|NX|N|)(['\"])(.*)\2$", re.DOTALL)


def literal_characters(raw: list) -> list[Token] | None:
    """A literal's one lexer token as its format prints it: the opening word with its prefix and delimiter (`"`, `'`, `X"`, `B"`,
    `BX"`, `N"`, `NX"`), each character the literal holds (a doubled delimiter is one), the closing delimiter: `" character... "`
    (§1985:IV.4.2.2.2.1, §2002:8.3.1.2.1.1 format 1), `B" boolean-character... "` (§2002:8.3.1.2.3.1), `N" character... "`
    (§2002:8.3.1.2.4.1); a hexadecimal `X` literal is its prefix, one `hex-character-sequence` and the closing word `…"` (§2002:8.3.1.2.1.1
    format 2). None for a token that is no literal and for a concatenation, which no format prints."""
    if len(raw) != 1 or raw[0][1] not in ("STRINGLIT", "HEXLIT", "BOOLLIT", "NATLIT") or not (m := LITERAL_TOKEN.match(raw[0][0])):
        return None
    prefix, quote, body = m.groups()
    if prefix == "X":
        return [(prefix + quote, "kw"), ("", "id"), ("…" + quote, "kw")]
    return [(prefix + quote, "kw"), *(("", "id") for _ in body.replace(quote * 2, quote)), (quote, "kw")]


def tokens_of(raw: list, keywords: "set[str] | frozenset[str]", rule: str = "") -> list[Token]:
    """A node's tokens as the matcher takes them; `keywords` are the words some format prints, which a user word may spell
    (`FUNCTION COS (...)`: COS is lexed a user word, and the format prints it required). The node of a `LITERAL_FRAMES` rule is
    its one token spelled out (`literal_characters`)."""
    if rule in LITERAL_FRAMES and (spelled := literal_characters(raw)) is not None:
        return spelled
    out: list[Token] = []
    for x, y in raw:
        if (tok := token_of(x, y, keywords)) is not None:
            # the invocation operator is two contiguous colons (§2002:8.4.2.4.1), and a format prints each as a word of its own
            out.extend([(":", "kw")] * 2 if tok == ("::", "kw") else [tok])
    return out


class Catalog:
    """The committed catalog, ready to match: each row's formats as trees, and the rules whose nodes carry them."""

    def __init__(self, data: dict) -> None:
        import inventory_view
        rules = grammar_rules()
        subjects = {r["rule-id"]: r["subject"] for r in inventory_view.inventory(data["edition"]) if r["kind"] == "FMT"}
        self.formats: list[tuple[str, int, formats.Node, list[dict]]] = []
        self.by_rule: dict[str, list[int]] = collections.defaultdict(list)
        #: the formats matched against a window of their frame's tokens (`WITHIN_ENTRY`)
        self.within_entry: set[int] = set()
        #: the formats matched against the entry's leading tokens (`ENTRY_PREFIX`), by the tokens each leaves out first
        self.entry_prefix: dict[int, int] = {}
        #: the formats matched against every run of their frame's tokens (`SUBFORMATS`)
        self.subformats: set[int] = set()
        for row, fmts in data["rows"].items():
            frames = frames_of(row, subjects[row], rules)
            for f in fmts:
                self.formats.append((row, f["format"], formats.from_json(f["tree"]), f["points"]))
                if row.split("-FMT-", 1)[1] in WITHIN_ENTRY:
                    self.within_entry.add(len(self.formats) - 1)
                if f["format"] in SUBFORMATS.get(row.split("-FMT-", 1)[1], {}):
                    self.subformats.add(len(self.formats) - 1)
                if row.split("-FMT-", 1)[1] in ENTRY_PREFIX:
                    self.entry_prefix[len(self.formats) - 1] = ENTRY_PREFIX[row.split("-FMT-", 1)[1]]
                for r in frames:
                    self.by_rule[r].append(len(self.formats) - 1)
        self.nodes_of = [points.number(t) for _, _, t, _ in self.formats]
        self.frames = sorted(self.by_rule)
        #: the frames `cobol points-batch` reads from the parse: the rest are read from the test's text
        self.parse_frames = [r for r in self.frames if r not in TEXT_FRAMES]
        self.keywords = frozenset(n.text for nodes in self.nodes_of for n in nodes if n.kind in (formats.WORD, formats.OPTIONAL))

    @staticmethod
    def without_context(tree: formats.Node) -> formats.Node | None:
        """The format without the words the printed page sets before a clause to show where it stands (`level-number data-name-1
        REDEFINES data-name-2`, `66 data-name-1 RENAMES ...`): the leading items up to the first required word that is no
        number. None when the format has none to drop."""
        if tree.kind != formats.SEQ:
            return None
        for cut, kid in enumerate(tree.kids):
            if any(n.kind == formats.WORD and not n.text.isdigit() for n in points.number(kid)):
                return formats.Node(formats.SEQ, kids=tree.kids[cut:]) if cut else None
        return None

    def credit(self, rule: str, tokens: list[Token]) -> set[str]:
        """The points of every format of `rule`'s rows that derive the node's whole text: as it stands, or without the entries
        nested at its end (a file description's record descriptions follow the format the page prints), and with or without the
        context words before a clause. A format of `WITHIN_ENTRY` derives a window of the node's tokens instead."""
        variants = [tokens]
        entries = TRAILING_ENTRIES.get(rule, ())
        n = len(tokens)
        while n > 0 and tokens[n - 1][1] == "ph" and tokens[n - 1][0] in entries:
            n -= 1
        if n < len(tokens):
            variants.append(tokens[:n])
        out: set[str] = set()
        for k in self.by_rule.get(rule, ()):
            row, number, tree, pts = self.formats[k]
            ids = {id(n): idx for idx, n in enumerate(self.nodes_of[k])}
            for toks in variants:
                for text in (self.windows(tree, toks) if k in self.within_entry
                             else self.runs(tree, toks) if k in self.subformats
                             else self.prefix(tree, toks, self.entry_prefix[k]) if k in self.entry_prefix else [toks]):
                    for root in (tree, self.without_context(tree)):
                        if root is None:
                            continue
                        m = Matcher(root, text)
                        if not m.credit():
                            continue
                        got = {(ids[i], e) for i, e in m.events if i in ids}
                        if root is not tree:
                            got.add((0, "format"))
                        out |= {p["id"] for p in pts if (p["node"], p["event"]) in got}
                        break
        return out

    @staticmethod
    def prefix(tree: formats.Node, tokens: list[Token], skip: int) -> list[list[Token]]:
        """The run of `tokens` after the first `skip` that the format derives, the longest (`ENTRY_PREFIX`): a clause or name the
        entry leaves out is the empty run, which a format whose items are all optional derives."""
        for b in range(len(tokens), skip - 1, -1):
            if Matcher(tree, tokens[skip:b]).credit():
                return [tokens[skip:b]]
        return []

    @staticmethod
    def runs(tree: formats.Node, tokens: list[Token]) -> list[list[Token]]:
        """Every run of `tokens` the format derives whole (`SUBFORMATS`): a part of a statement as the statement writes it."""
        found = [tokens[a:b] for a in range(len(tokens)) for b in range(a + 1, len(tokens) + 1) if Matcher(tree, tokens[a:b]).credit()]
        # a format whose every portion is optional is also written by writing none of them: the empty run (§2002:5.2.6.2, a bracketed
        # portion may be left out)
        return ([[]] if Matcher(tree, []).credit() else []) + found

    @staticmethod
    def windows(tree: formats.Node, tokens: list[Token]) -> list[list[Token]]:
        """The runs of `tokens` that begin at the format's first word and reach as far as the format derives (`WITHIN_ENTRY`): per
        starting word the longest run, since a clause written in full is not also the shorter clause."""
        lead = next(n.text for n in points.number(tree) if n.kind == formats.WORD)
        out = []
        for a, (text, kind) in enumerate(tokens):
            if text == lead and kind in ("kw", "id"):
                for b in range(len(tokens), a, -1):
                    if Matcher(tree, tokens[a:b]).credit():
                        out.append(tokens[a:b])
                        break
        return out


def numbered(data: dict) -> list[str]:
    """The catalog's point ids in catalog order (rows, formats, points): a point's number is its place in this list."""
    return [p["id"] for fmts in data["rows"].values() for f in fmts for p in f["points"]]


def encode(numbers: list[int]) -> str:
    """Point numbers as ranges, `3-17,21`: a test credits hundreds of points, and a record of ids would weigh megabytes."""
    out, run = [], []
    for n in sorted(set(numbers)):
        if run and n == run[-1] + 1:
            run.append(n)
            continue
        if run:
            out.append(f"{run[0]}-{run[-1]}" if len(run) > 1 else str(run[0]))
        run = [n]
    if run:
        out.append(f"{run[0]}-{run[-1]}" if len(run) > 1 else str(run[0]))
    return ",".join(out)


def decode(text: str) -> list[int]:
    out: list[int] = []
    for part in filter(None, text.split(",")):
        lo, _, hi = part.partition("-")
        out.extend(range(int(lo), int(hi or lo) + 1))
    return out


def read_entries(edition: str = "85", directory: Path = POINTS_DIR) -> dict[str, dict[str, str]]:
    """test id -> its record at `edition` (RECORD_FIELDS), one file per test (`wiseowl/points/<test id>.json`), read through
    the harness's one reader of such a registry. A file of any other shape is refused, and every one is named."""
    import config
    entries, problems = config.load_sidecars(directory, directory.parent)   # a problem names `points/<file>`
    if problems:
        raise RuntimeError(f"wiseowl/points/ is malformed: {problems[0]}")
    out: dict[str, dict[str, str]] = {}
    bad: list[str] = []
    for test, by_edition in entries.items():
        if not isinstance(by_edition, dict) or not all(
                isinstance(e, dict) and sorted(e) == sorted(RECORD_FIELDS) and all(isinstance(v, str) for v in e.values())
                for e in by_edition.values()):
            bad.append(test)
        elif edition in by_edition:
            out[test] = by_edition[edition]
    if bad:
        raise RuntimeError(f"{len(bad)} points record(s) are not {{edition: {{{', '.join(RECORD_FIELDS)}}}}} (coverage.py "
                           f"--record): {sorted(bad)}")
    return out


def read_record(edition: str = "85", directory: Path = POINTS_DIR, ids: list[str] | None = None,
                entries: dict[str, dict[str, str]] | None = None) -> dict[str, set[str]]:
    """test id -> the points its record credits at `edition` (`read_entries`, or the `entries` already read). `ids` is
    `numbered(catalog)`; a number past its end is a record of another catalog, and every test holding one is named."""
    ids = numbered(points.load(edition)) if ids is None else ids
    out: dict[str, set[str]] = {}
    lacking: list[str] = []
    for test, entry in (read_entries(edition, directory) if entries is None else entries).items():
        try:
            out[test] = {ids[n] for n in decode(entry["points"])}
        except (ValueError, IndexError):
            lacking.append(test)
    if lacking:
        raise RuntimeError(f"{len(lacking)} points record(s) name point numbers the catalog lacks (coverage.py --record): "
                           f"{sorted(lacking)}")
    return out


def translation_failures(edition: str) -> set[str]:
    """The ids of the tests accepted at `edition` that WiseOwl fails to translate, by its failure record (`measurements.py`,
    kb/Work PB7195): a test WiseOwl cannot parse has no parse to credit, so it credits no points and needs no points record, and
    that record is what says it. A test with no such record that does not parse is a failure of this module."""
    import measurements
    return measurements.failure_counts(SUITE, "wiseowl", edition)["unparsed"]


def accepted(edition: str) -> list:
    import obligations
    _, cases, _inputs = obligations.facts_of_repository(edition)
    return [c for c in cases if c.tree == "cases" and edition in c.accept]


def inputs_of(cat: "Catalog", catalog_digest: str, tests: list) -> dict[str, dict[str, str]]:
    """test id -> what its record is measured from (RECORD_FIELDS less the points): the test's text, the catalog and the way
    the parse is read and credited (`reading_digest`), each a digest. `unmet` compares each record with its test's, so a
    test, a catalog or a reading that changed since that test's record fails loudly instead of being counted."""
    reading = reading_digest(cat)
    return {c.test_id: {"text": hashlib.sha256((SUITE / c.path).read_bytes()).hexdigest()[:12], "catalog": catalog_digest,
                        "reading": reading} for c in sorted(tests, key=lambda c: c.test_id)}


def reading_digest(cat: "Catalog") -> str:
    """The digest of `reading_of`, which a record names as the reading it was measured under."""
    return hashlib.sha256(json.dumps(reading_of(cat)).encode()).hexdigest()[:12]


#: The directory whose modules the key follows (this one), and the directories this module puts AHEAD of it on its import
#: path (scripts/spec, inserted at the front after this directory): a name found there is imported from there instead.
MEASURE_DIR = HERE
SHADOWING_DIRS = (REPO / "scripts" / "spec",)


def measure_sources(start: Path = HERE / "coverage.py", here: Path = MEASURE_DIR,
                    shadowing: tuple[Path, ...] = SHADOWING_DIRS) -> dict[str, str]:
    """Repository path -> source text of every module the measure is built from: `start` and, transitively, each module
    of `here` (the harness) it imports at module level. The set is read from the import statements, never listed by
    hand, so a harness helper a later change adds to the measure is in the key the moment it is imported.

    Left out, so editing them does not stale every record:
    - an import inside a function (`accepted`'s obligations, `check`'s reachable), which chooses which tests are measured
      or audits the record, never what a test credits;
    - a module outside the harness (`scripts/spec`'s figure and page readers, `scripts/standard_streams`), which either
      builds the catalog from the transcription, whose digest the record holds beside this one, or sets up the console.

    A harness module whose name a module in `shadowing` also has would be imported from there, not from the harness, so the
    key would hold the wrong text: that raises, naming both."""
    def located(name: str) -> Path | None:
        if not (here / f"{name}.py").is_file():
            return None
        if (shadow := next((d / f"{name}.py" for d in shadowing if (d / f"{name}.py").is_file()), None)) is not None:
            raise RuntimeError(f"{shadow.relative_to(REPO).as_posix()} shadows {(here / f'{name}.py').relative_to(REPO).as_posix()} "
                               f"on the measure's import path: rename one, so the key holds the module the measure imports")
        return here / f"{name}.py"

    found: dict[Path, str] = {}
    todo = [start]
    while todo:
        path = todo.pop()
        if path in found:
            continue
        found[path] = path.read_bytes().replace(b"\r\n", b"\n").decode("utf-8")   # one key on every checkout
        for node in ast.parse(found[path]).body:
            names = [a.name for a in node.names] if isinstance(node, ast.Import) else \
                [node.module] if isinstance(node, ast.ImportFrom) and node.module and not node.level else []
            todo += [p for p in (located(n.split(".")[0]) for n in names) if p is not None]
    return {p.relative_to(REPO).as_posix(): text for p, text in sorted(found.items())}


def reading_of(cat: "Catalog") -> list:
    """Everything that decides which points a parse node credits, other than the parse itself (WHAT EACH CHECK SEES): the
    catalog's frames and the source of every module the measure is built from (`measure_sources`: this module's tables,
    frames and matcher, the formats, the text frames and the source text they read, cobol_text). A change to any of them makes a
    record measured before it stale."""
    return [cat.frames, sorted(measure_sources().items())]


def unmet(edition: str) -> int:
    """The points no recorded test credits and no upheld refuter ruling excludes: the `points` term of `suite_status.py`. Raises when a record is not a measure of
    its test, the catalog and the reading as they stand (`inputs_of`): a test accepted at `edition` with no record, a record
    of an older catalog or reading, of a test that changed, or naming a point number the catalog lacks; each refusal names
    every test it holds."""
    data = points.load(edition)
    tests = accepted(edition)
    entries = read_entries(edition)
    if (missing := sorted({c.test_id for c in tests} - set(entries) - translation_failures(edition))):
        raise RuntimeError(f"{len(missing)} test(s) accepted at {edition} have no points record (coverage.py --record): {missing}")
    tests = [c for c in tests if c.test_id in entries]     # a test WiseOwl fails to translate credits nothing
    want = inputs_of(Catalog(data), points.digest(data), tests)
    if (other := sorted(t for t, w in want.items()
                        if (entries[t]["catalog"], entries[t]["reading"]) != (w["catalog"], w["reading"]))):
        raise RuntimeError(f"{len(other)} test(s) were measured from another catalog or another reading of the parse "
                           f"(coverage.py --record): {other}")
    if (changed := sorted(t for t, w in want.items() if entries[t]["text"] != w["text"])):
        raise RuntimeError(f"{len(changed)} test(s) changed since their points were recorded (coverage.py --record): {changed}")
    record = read_record(edition, ids=numbered(data), entries=entries)
    import reachable
    return len(points.point_ids(data) - {p for c in tests for p in record[c.test_id]} - reachable.upheld(data))


def unframed(edition: str) -> int:
    """The points of the rows no frame carries yet (`UNFRAMED`): owed until a test can credit them, and counted apart so the
    status line shows how much of the owed count is the reading's and not the tests'."""
    data = points.load(edition)
    return sum(len(f["points"]) for row, fmts in data["rows"].items() if row.startswith("2002-")
               and row.split("-FMT-", 1)[1] in UNFRAMED for f in fmts)


def argued_upheld(edition: str) -> int:
    """The points that no test credits and that leave the owed count because a refuter upheld the argument that no portable program
    earns them (`reachable.upheld`): the status line prints them beside the owed ones, so the exclusion is never silent."""
    import reachable
    data = points.load(edition)
    record = read_record(edition)
    credited = {p for c in accepted(edition) for p in record.get(c.test_id, ())}
    return len(reachable.upheld(data) - credited)


def cobol_dll(given: str | None) -> Path:
    found = [Path(given)] if given else sorted((REPO / "src" / "WiseOwl.Cobol.Cli" / "bin" / "Debug").glob("*/cobol.dll"))
    if not found or not found[0].is_file():
        raise RuntimeError("no built cobol.dll: build WiseOwl.Cobol.sln, or pass --cobol")
    return found[0]


def read_parses(dll: Path, tests: list, frames: list[str], operands: tuple[str, ...], flat: tuple[str, ...], edition: str):
    """`cobol points-batch` over `tests`: yields (case, parsed, nodes) in order, the nodes of the rules `frames` with the rules
    `operands` one token each. The manifest and the output are written outside every git tree and removed after."""
    import tempfile
    with tempfile.TemporaryDirectory(prefix="points-") as tmp:
        manifest, out = Path(tmp) / "manifest.tsv", Path(tmp) / "out.jsonl"
        manifest.write_text("".join(f"{SUITE / c.path}\t{edition}\t{c.source_format}\n" for c in tests), encoding="utf-8", newline="\n")
        with out.open("wb") as fh:
            run = subprocess.run(["dotnet", str(dll), "points-batch", str(manifest), "--frames", ",".join(frames),
                                  "--operands", ",".join(operands), "--flat", ",".join(flat)], stdout=fh, stderr=subprocess.PIPE)
        if run.returncode != 0:
            raise RuntimeError(f"cobol points-batch exited {run.returncode}: {run.stderr.decode(errors='replace')[:400]}")
        lines = out.read_text(encoding="utf-8").splitlines()
    if len(lines) != len(tests):
        raise RuntimeError(f"cobol points-batch printed {len(lines)} line(s) for {len(tests)} test(s)")
    for c, line in zip(tests, lines):
        entry = json.loads(line)
        yield c, entry["parsed"], entry["nodes"]


def parse_credit(cat: "Catalog", tests: list, dll: Path, edition: str) -> tuple[dict[str, set[str]], list[str], int]:
    """test id -> the points its parse by `dll` credits at `edition`, the ids of the tests that did not parse, and how many distinct
    node shapes were credited. `tests` are objects with `test_id`, `path` (relative to the suite, or absolute) and `source_format`."""
    credited: dict[str, set[str]] = {}
    cache: dict[tuple, set[str]] = {}
    refused = []
    text_rules = {r for r in cat.frames if r in TEXT_FRAMES}
    own = own_operands(edition)
    readings = [(frames, operands, flat) for frames, operands, flat in
                [([r for r in cat.parse_frames if r not in own], OPERAND_RULES, FLAT_FRAMES),
                 *(([r for r in cat.parse_frames if own.get(r) is operands], operands, ())
                   for operands in dict.fromkeys(own.values()))] if frames]
    parses = zip(*(read_parses(dll, tests, frames, operands, flat, edition) for frames, operands, flat in readings))
    for per_reading in parses:
        c, parsed = per_reading[0][0], all(p[1] for p in per_reading)
        if not parsed:
            refused.append(c.test_id)
            continue
        got: set[str] = set()
        read = [(n["rule"], tokens_of(n["tokens"], cat.keywords, n["rule"])) for p in per_reading for n in p[2]]
        if text_rules:
            read += [(r, t) for r, t in text_frames.nodes_of(SUITE / c.path, c.source_format, cat.keywords) if r in text_rules]
        for rule, toks in read:
            key = (rule, tuple(toks))
            if key not in cache:
                cache[key] = cat.credit(rule, toks)
            got |= cache[key]
        credited[c.test_id] = got
    return credited, refused, len(cache)


def measure(cat: "Catalog", tests: list, dll: Path, edition: str) -> dict[str, set[str]]:
    """test id -> the points its parse by `dll` credits at `edition`; raises naming every test that did not parse."""
    credited, refused, shapes = parse_credit(cat, tests, dll, edition)
    if (unexplained := sorted(set(refused) - translation_failures(edition))):
        raise RuntimeError(f"{len(unexplained)} test(s) accepted at {edition} did not parse and have no WiseOwl failure record "
                           f"saying so (measurements.py record --compiler wiseowl): {unexplained}")
    print(f"measured {len(credited)} test(s), {shapes} distinct node shapes"
          + (f"; {len(refused)} that WiseOwl fails to translate credit nothing" if refused else ""))
    return credited


def record_text(edition: str, numbers: list[int], inputs: dict[str, str], held: dict | None = None) -> str:
    """The one spelling of a test's record file (RECORD_FIELDS, in order), so a test whose credit and inputs did not move is
    rewritten byte for byte. `held` is the file's other editions' records, which stay as they are: a test accepted at two
    editions has one file holding both."""
    return json.dumps({**(held or {}), edition: {"points": encode(numbers), **{k: inputs[k] for k in RECORD_FIELDS[1:]}}}) + "\n"


def held_records(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {}


def record(edition: str, dll: Path) -> int:
    data = points.load(edition)
    cat = Catalog(data)
    tests = accepted(edition)
    credited = measure(cat, tests, dll, edition)
    inputs = inputs_of(cat, points.digest(data), tests)
    POINTS_DIR.mkdir(parents=True, exist_ok=True)
    index = {pid: n for n, pid in enumerate(numbered(data))}
    for test, ids in credited.items():
        path = POINTS_DIR / f"{test}.json"
        path.write_text(record_text(edition, [index[i] for i in ids], inputs[test], held_records(path)), encoding="utf-8", newline="\n")
    for old in sorted(POINTS_DIR.glob("*.json")):
        if old.stem not in credited:                       # a test that no longer accepts the edition keeps no record of it
            held = held_records(old)
            if held.pop(edition, None) is None:
                continue
            if held:
                old.write_text(json.dumps(held) + "\n", encoding="utf-8", newline="\n")
            else:
                old.unlink()
    print(f"recorded {len(credited)} test(s)")
    return unproven(cat, data, credited, dll, edition)


def unproven(cat: "Catalog", data: dict, credited: dict[str, set[str]], dll: Path, edition: str) -> int:
    """Exit 1 naming each point that no accepted test credits and no witness program earns (`reachable.prove`): a point of the
    catalog no legal program can credit is a catalog error, and the owed points are exactly the ones a test has not yet shown."""
    import reachable
    owed = points.point_ids(data) - set().union(*credited.values(), set())
    if (bad := reachable.prove(cat, data, owed, dll, edition)):
        print(*bad[:40], sep=chr(10))
        print(f"=== POINTS {edition}: CATALOG ERROR — {len(bad)} owed point(s) no legal program earns (reachable.prove) ===")
        return 1
    return 0


def verify(edition: str, dll: Path) -> int:
    """The nightly's check (kb/Work PB6565): the record is what `dll`'s parse of each test credits, which `check` cannot see.
    It runs `check` first (its refusal is this check's, exit 1), then re-measures without writing; exit 1 names every test
    whose credit differs."""
    if (rc := check(edition)) != 0:
        return rc
    cat = Catalog(points.load(edition))
    tests = accepted(edition)
    rec = read_record(edition)
    got = measure(cat, tests, dll, edition)
    if (differ := sorted(t for t, ids in got.items() if rec.get(t) != ids)):
        print(f"=== POINTS {edition}: STALE — {len(differ)} test(s) credit other points under this build's parse than the "
              f"record says (coverage.py --record): {differ} ===")
        return 1
    if (rc := unproven(cat, points.load(edition), got, dll, edition)) != 0:
        return rc
    print(f"=== POINTS {edition}: CURRENT — the record is this build's parse of {len(got)} test(s) ===")
    return 0


def check(edition: str) -> int:
    """The landing check and gate audit (kb/Work PB6563): a record that `unmet` refuses is exit 1, so a test accepted at
    `edition` cannot land without its points (the `points` term of `suite_status.py` reads ERROR otherwise, unseen); so is a
    catalog with a point the matcher cannot credit on any text of its format (`reachable.unearnable`; that a legal program
    earns each owed point is `record`'s and `verify`'s, which have the build)."""
    try:
        unmet(edition)
    except RuntimeError as e:
        print(f"=== POINTS {edition}: STALE — {e} ===")
        return 1
    import reachable
    if (unearnable := reachable.unearnable(points.load(edition))):
        print(*unearnable[:20], sep=chr(10))
        print(f"=== POINTS {edition}: CATALOG ERROR — {len(unearnable)} point(s) the matcher credits on no text of their format (reachable.py) ===")
        return 1
    print(f"=== POINTS {edition}: CURRENT ===")
    return 0


def report(edition: str) -> int:
    unmet(edition)                                         # a missing or stale record fails here, as the status line's does
    data = points.load(edition)
    ids = points.point_ids(data)
    tests = {c.test_id for c in accepted(edition)}
    rec = read_record(edition)
    got = {p for t in tests for p in rec.get(t, ())}
    per_row: dict[str, list[int]] = {}
    for row, fmts in data["rows"].items():
        mine = {p["id"] for f in fmts for p in f["points"]}
        per_row[row] = [len(mine), len(mine & got)]
    for row, (n, c) in per_row.items():
        print(f"{row:<28} {c:>4} of {n:<4} credited")
    print(f"=== POINTS {edition}: {len(ids)} points in {len(per_row)} rows · {len(got & ids)} credited · {len(ids - got)} owed ===")
    return 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--edition", required=True, choices=points.EDITIONS)
    ap.add_argument("--record", action="store_true", help="parse every test accepted at the edition and write wiseowl/points/")
    ap.add_argument("--check", action="store_true",
                    help="exit 1 when the record is not a measure of the tests' text, the catalog and the reading as they stand "
                         "(a test with no record, a changed test, another catalog or reading, a point the catalog lacks), naming "
                         "every test; the landing's check and a gate audit (kb/Work PB6563). It reads no build, so it cannot see "
                         "a compiler change that alters a parse: --verify can (kb/Work PB6565)")
    ap.add_argument("--verify", action="store_true",
                    help="--check, then re-parse every test with the built cobol and exit 1 naming every test whose credit "
                         "differs from the record; writes nothing (the nightly's check, kb/Work PB6565)")
    ap.add_argument("--cobol", help="the built cobol.dll (default: src/WiseOwl.Cobol.Cli/bin/Debug/*/cobol.dll)")
    args = ap.parse_args(argv)
    try:
        if args.record:
            return record(args.edition, cobol_dll(args.cobol))
        if args.verify:
            return verify(args.edition, cobol_dll(args.cobol))
        if args.check:
            return check(args.edition)
        return report(args.edition)
    except (RuntimeError, points.CatalogError) as e:
        print(f"=== POINTS {args.edition}: ERROR — {e} ===")
        return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
