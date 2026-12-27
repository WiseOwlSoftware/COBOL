#!/usr/bin/env python3
"""grammar.py — THE TEXTMATE GRAMMAR of the VS Code extension (editors/vscode/), its word lists taken from the compiler's own.

    python scripts/vscode/grammar.py --write     # editors/vscode/syntaxes/cobol.tmLanguage.json
    python scripts/vscode/grammar.py --check     # the file is what --write would write (exit 1 otherwise)

THE WORDS. No word is typed here that the compiler has a table of. The reserved words are the union of the four editions
(tests/version-matrix/reserved-words.json) and the context-sensitive words those of
tests/version-matrix/context-sensitive-words.json, the two files the edition tables of WiseOwl.Cobol.Editions are generated
with; the functions are those of intrinsic-introductions.json, and the directives the `directiveWords` of the construct
catalogue. The statements, the figurative constants, the section names and the paragraphs that hold a comment-entry are read
from the parser's grammar. VsCodeExtensionTests holds the lists of the written file to the C# tables themselves.

THE FORM of the source. A TextMate grammar reads one line at a time and cannot see the compiler's options, so the first line
that is not blank decides between fixed and free form, a `>>SOURCE FORMAT` directive decides again, and a line that the form
decided on cannot hold (text through column 7 of a fixed-form line, a sequence number on a free-form one) corrects a wrong first
answer. A line of fixed form is one match, whose groups are its areas, so no rule reads past column 72 or before column 8.

THE EXPRESSIONS are Oniguruma's, kept to what .NET's Regex reads in the same way, because the unit test runs the grammar with it.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections.abc import Iterable
from pathlib import Path
from typing import Any

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402

GRAMMAR = "editors/vscode/syntaxes/cobol.tmLanguage.json"
MATRIX = "tests/version-matrix"
PARSER = "src/WiseOwl.Cobol.Frontend/Grammar/Core"

#: The statements the text-manipulation stage reads before the parser runs, so the parser's grammar holds no rule for them (§2023:7.2).
TEXT_STATEMENTS = ("COPY", "REPLACE")

#: A character of a COBOL word (§2023:8.3.2.1), the extended letters included, and a word that is written whole.
W = r"[\p{L}\p{M}\p{N}_-]"
NAME = rf"[\p{{L}}\p{{N}}]{W}*"
BEFORE, AFTER = f"(?<!{W})", f"(?!{W})"

#: Fewer words than this and a source has another shape than the one read here.
LEAST = {"statements": 60, "figurative": 11, "reserved": 300, "context": 50, "functions": 90, "directives": 15, "divisions": 4,
         "sections": 8, "commentEntries": 6, "identifications": 5}


# ── the word lists ────────────────────────────────────────────────────────────────────────────────────────────────────────


def _json(path: str) -> Any:
    return json.loads((REPO / path).read_text(encoding="utf-8"))


def _parser_grammar() -> str:
    """The parser's grammar files as one text, without comments."""
    texts = [p.read_text(encoding="utf-8") for p in sorted((REPO / PARSER).glob("*.g4"))]
    return re.sub(r"//[^\n]*", "", "\n".join(texts))


def _rule(grammar: str, name: str) -> str:
    found = re.search(rf"^{name}\s*:(.*?);", grammar, re.M | re.S)
    if found is None:
        raise SystemExit(f"grammar.py: the parser's grammar has no rule {name}")
    return found.group(1)


def words() -> dict[str, list[str]]:
    """Each class of word the grammar colors; no word is in two of the first four."""
    grammar = _parser_grammar()
    spelling = dict(re.findall(r"^([A-Z0-9_]+)\s*:\s*'([A-Z0-9-]+)'", grammar, re.M))

    def spelled(tokens: Iterable[str]) -> set[str]:
        return {spelling[t] for t in tokens}

    reserved = {w["word"] for w in _json(f"{MATRIX}/reserved-words.json")["words"]}
    context = {w["word"] for w in _json(f"{MATRIX}/context-sensitive-words.json")["words"]}
    functions = {f for e in _json(f"{MATRIX}/intrinsic-introductions.json")["editions"] for f in e["functions"]}
    directives = {w for p in sorted((REPO / MATRIX / "constructs").glob("*.json"))
                  for w in json.loads(p.read_text(encoding="utf-8")).get("directiveWords") or []}

    # A statement's rule is named for its verb (goToStatement, searchAllStatement), or a predicate before it names the verb. NEXT
    # SENTENCE is a phrase, and NEXT a word of READ and of the column and line clauses.
    named = {verb.upper() for alternative in _rule(grammar, "statement").split("|")
             for verb in re.findall(r'[wW]ord(?:Ahead)?\("([A-Z]+)"\)', alternative) or re.findall(r"\b([a-z]+)[A-Za-z]*Statement\b", alternative)}
    verbs = named & (reserved | context) - {"NEXT"} | set(TEXT_STATEMENTS)
    statements = verbs | {w for w in reserved if w.startswith("END-") and w[4:] in verbs}

    figurative = spelled(t for r in ("zeroWord", "spaceWord", "highValueWord", "lowValueWord", "quoteWord")
                         for t in re.findall(r"[A-Z_]+", _rule(grammar, r)))
    figurative |= reserved & {"NULL", "NULLS"}
    # The usages every COBOL compiler has beside COMP, which this one reads too and no edition reserves.
    computational = {s for s in spelling.values() if re.fullmatch(r"COMP(UTATIONAL)?-\d", s)}
    found = {
        "statements": statements,
        "figurative": figurative,
        "reserved": (reserved | computational) - statements - figurative,
        "context": context - reserved - statements - figurative,
        "functions": functions,
        "directives": directives,
        "divisions": spelled(re.findall(r"([A-Z_]+) DIVISION\b", grammar)),
        "sections": spelled(re.findall(r"([A-Z_]+) SECTION DOT", grammar)),
        "commentEntries": spelled(re.findall(r"([A-Z_]+) DOT commentEntry", grammar)),
        "identifications": {w for w in reserved if w.endswith("-ID")},
    }
    for name, least in LEAST.items():
        if len(found[name]) < least:
            raise SystemExit(f"grammar.py: {len(found[name])} {name} were read and at least {least} are known: a source has another shape")
    return {k: sorted(v) for k, v in found.items()}


# ── the grammar ───────────────────────────────────────────────────────────────────────────────────────────────────────────


def _any(of: Iterable[str]) -> str:
    """An expression for exactly these words. Words that begin alike share their beginning, so a word is refused at its first
    letters: with a plain list of 500 words the editor took a second for a thousand lines."""
    after: dict[str, list[str]] = {}
    for word in of:
        after.setdefault(word[:1], []).append(word[1:])
    ends = "" in after
    after.pop("", None)
    arms = [first + (_any(rest) if rest != [""] else "") for first, rest in sorted(after.items())]
    if not arms:
        return ""
    if len(arms) == 1 and not ends:
        return arms[0]
    return f"(?:{'|'.join(arms)}){'?' if ends else ''}"


def _scope(name: str, **rest: Any) -> dict[str, Any]:
    return {"name": f"{name}.cobol", **rest}


def _rules(*names: str) -> dict[str, Any]:
    return {"patterns": [{"include": f"#{n}"} for n in names]}


def _match(expression: str, captures: dict[int, str | dict[str, Any]], **rest: Any) -> dict[str, Any]:
    """A rule whose groups have scopes (a string) or rules of their own (a pattern list)."""
    return {"match": expression, **rest, "captures": _groups(captures)}


def _groups(captures: dict[int, str | dict[str, Any]]) -> dict[str, Any]:
    return {str(n): _scope(c) if isinstance(c, str) else c for n, c in captures.items()}


SEQUENCE, IDENTIFICATION = "comment.line.sequence-area", "comment.line.identification-area"
ENTRY = "comment.block.comment-entry"
PERIOD = "punctuation.terminator.period"
CLAUSE = "keyword.other.clause"
FIGURATIVE = "constant.language.figurative"


def _fixed(indicator: str, mark: str | None, text: str | dict[str, Any]) -> dict[str, Any]:
    """A fixed-form line with `indicator` in column 7: columns 1 to 6, column 7, columns 8 to 72 and the rest (§2023:6.3)."""
    areas: dict[int, str | dict[str, Any]] = {1: SEQUENCE, 3: text, 4: IDENTIFICATION}
    if mark is not None:
        areas[2] = mark
    return _match(rf"^(.{{6}})({indicator})(.{{0,65}})(.*)$", dict(sorted(areas.items())))


def _literals(prefix: str, scope: str) -> list[dict[str, Any]]:
    """A literal in each quotation symbol; a literal with no closing symbol, one the next line continues, runs to the end."""
    return [_match(rf"(?i){BEFORE}({prefix})({q})((?:[^{q}]|{q}{q})*)({q}|$)" if prefix else rf"()({q})((?:[^{q}]|{q}{q})*)({q}|$)",
                   {1: "storage.type.string", 2: "punctuation.definition.string.begin",
                    3: {"patterns": [_scope("constant.character.escape", match=q + q)]}, 4: "punctuation.definition.string.end"},
                   name=f"string.quoted.{kind}{scope}.cobol")
            for q, kind in (('"', "double"), ("'", "single"))]


#: The kinds of literal with a prefix, which the lines that continue one do not repeat: the prefixes and the scope.
KINDS = {"boolean": ("BX", "B"), "national": ("NX", "N"), "hexadecimal": ("X",)}
#: The rest of a line that goes on with a literal, and the text before a literal: whole literals and no comment.
PIECE = r"(?:\"(?:[^\"]|\"\")*\"|'(?:[^']|'')*')"
BEFORE_IT = r"(?:[^\"'*]|\*(?!>)|\"[^\"]*\"|'[^']*')*"


def _continued(form: str) -> list[dict[str, Any]]:
    """The regions of a literal that goes on in the next lines (§2023:6.2.3.2 SR4, §2023:6.3.5, §2023:6.4.2): one that ends with the floating indicator
    `"-` goes on until a piece without it, and in fixed form one with no closing symbol goes on while column 7 holds a hyphen.
    Comment lines and blank lines may stand between."""
    fixed = form == "fixed"
    start = "^.{7}" if fixed else "^"
    line = r"^(.{6})(?: |([Dd]))(.{0,65})(.*)$"
    ends = r"-\s*(?:$|(?<=^.{72}))" if fixed else r"-\s*$"
    rules = []
    for kind, prefixes in KINDS.items():
        def areas(*text: str) -> dict[str, Any]:
            return _groups({1: SEQUENCE, 2: "keyword.control.indicator.debugging", 3: _rules(*text), 4: IDENTIFICATION})

        goes_on = f"{kind}-continued"
        prefix = f"(?:{'|'.join(prefixes)})"
        if fixed:
            unclosed = "|".join(rf"(?<=(?i:{p}))(?<!{W}{'.' * len(p)})" for p in prefixes)
            rules += [
                {
                    "begin": rf"(?i)^(?=.*[\"']-)(?=.*{prefix}[\"'])(?={start}{BEFORE_IT}{BEFORE}{prefix}{PIECE}{ends}){line[1:]}",
                    "beginCaptures": areas("program-text"),
                    "end": rf"^(?!.{{7}}\s*{PIECE}{ends})(?=.{{6}}[ Dd]\s*[\"']){line[1:]}|^(?!.{{6}}(?:[*/]|[ Dd]\s*[\"']|\s*$)|.{{0,6}}$)",
                    "endCaptures": areas(goes_on, "code"),
                    "patterns": [
                        _fixed("[*/]", "comment.line.indicator", "comment.line.indicator"),
                        _fixed("[ Dd]", "keyword.control.indicator", _rules(goes_on, "code")),
                    ],
                },
                {
                    "begin": rf"(?i)^(?=.*{prefix}[\"'])(?={start}(?>{BEFORE_IT})(?:{unclosed})[\"']){line[1:]}",
                    "beginCaptures": areas("program-text"),
                    "while": r"^(?=.{6}(?:[*/]|-\s*[\"']|\s*$)|.{0,6}$)",
                    "patterns": [
                        _fixed("[*/]", "comment.line.indicator", "comment.line.indicator"),
                        _fixed("-", "keyword.control.indicator.continuation", _rules(goes_on, "code")),
                    ],
                },
            ]
        else:
            rules.append({
                "begin": rf"(?i){BEFORE}({prefix}{PIECE})(?={ends})", "beginCaptures": _groups({1: _rules("literal")}),
                "end": r"(?<=[\"'])(?!-)|^(?!\s*(?:[\"']|\*>|$))",
                "patterns": [{"include": f"#{goes_on}"}, {"include": "#comment"}, {"include": "#symbol"}],
            })
    return rules


def grammar() -> dict[str, Any]:
    w = words()
    keyword = _any([*w["statements"], *w["figurative"], *w["reserved"]]) + AFTER
    name = f"(?!{keyword})({NAME})"
    entries = _any(w["commentEntries"])

    # What tells the form of a line. A sequence number is six digits, digits after spaces, or a tag of six letters and digits.
    named = r"^(?i:(?=.{0,6}\s*>>\s*SOURCE\s+(?:FORMAT\s+)?(?:IS\s+)?%s" + AFTER + "))"
    names_free, names_fixed = named % "FREE", named % "FIXED"
    number = r"(?:[0-9]{6}| {6}|(?= *[0-9]+[ */Dd-])[ 0-9]{6}|(?=[A-Za-z]*[0-9])[A-Za-z0-9]{6})"
    looks_fixed = rf"^(?={number}(?:[ */-]|[Dd] )| {{0,5}}\t)"
    is_free = r"^(?=[^\t]{6}(?:[^\s*/Dd-]|[Dd][\p{L}\p{N}-]))(?![0-9]{6})|^(?=[0-9]{1,2} {1,3}\p{L})"
    is_fixed = r"^(?=[0-9]{6}[ */-]| {6}[*/](?!>))"

    # A level-number and the name it describes. A number before one of these words is an operand the statement goes on with.
    goes_on = _any(("TIMES", "THRU", "THROUGH", "TO", "BY", "FROM", "INTO", "GIVING", "AND", "OR")) + AFTER
    level = rf"([0-9]{{1,2}})(?=\s*$|\s+(?!{goes_on})[\p{{L}}\p{{N}}])(?:(\s+){name})?"
    level_scopes: dict[int, str | dict[str, Any]] = {2: "constant.numeric.level-number", 4: "variable.other.definition"}

    def region(form: str, begin: str, *end: str) -> dict[str, Any]:
        return {"name": f"meta.{form}-form.cobol", "begin": begin, "end": "|".join(end), "patterns": [{"include": f"#{form}-line"}]}

    def opening(start: str, paragraph: str) -> list[dict[str, Any]]:
        """The rules of the first word of a line: a level-number with the name it describes, a section and a paragraph."""
        return [
            _match(rf"(?i){start}(\s*){name}(?=\s+SECTION{AFTER})", {2: "entity.name.function.section"}),
            _match(rf"(?i){start}(\s*){level}", level_scopes),
            _match(rf"(?i){start}({paragraph}){name}(?=\s*\.(?:\s|$))", {2: "entity.name.function.paragraph"}),
            {"include": "#code"},
        ]

    return {
        "information_for_contributors": [
            "Written by scripts/vscode/grammar.py from the compiler's word tables: change the script or its sources and run it with --write.",
        ],
        "name": "COBOL",
        "scopeName": "source.cobol.wiseowl",
        "fileTypes": ["cob", "cbl", "cobol", "cpy"],
        "patterns": [
            region("free", names_free, names_fixed),
            region("fixed", names_fixed, names_free),
            region("fixed", looks_fixed, is_free, names_free, names_fixed),
            region("free", r"^(?=.*\S)", is_fixed, names_free, names_fixed),
        ],
        "repository": {
            "fixed-line": {"patterns": [
                # The directive that ends free form stands where free form lets it, in the columns of the sequence area too.
                _match(r"(?i)^( {0,6})(>>\s*SOURCE\b.*)$", {2: _rules("directive")}),
                {   # A paragraph whose text is a comment-entry, which goes on until a line has text in area A (§1985:IV.4.2.2).
                    "begin": rf"(?i)^(.{{6}})( )( {{0,3}})({entries})(\s*)(\.)((?:(?!(?<=^.{{72}})).)*)(.*)$",
                    "beginCaptures": _groups({1: SEQUENCE, 4: "keyword.other.paragraph", 6: PERIOD, 7: ENTRY, 8: IDENTIFICATION}),
                    "while": r"^(?=.{6}(?:[*/]| {5}|\s*$)|.{0,6}$)",
                    "patterns": [_fixed("[*/]", "comment.line.indicator", "comment.line.indicator"), _fixed(".", ENTRY, ENTRY)],
                },
                _fixed("[*/]", "comment.line.indicator", "comment.line.indicator"),
                *_continued("fixed"),
                _fixed("[Dd]", "keyword.control.indicator.debugging", _rules("program-text")),
                _fixed("-", "keyword.control.indicator.continuation", _rules("code")),
                _match(r"^([^\t]{0,6})(\t)(.*)$", {1: SEQUENCE, 3: _rules("code")}),
                _fixed(".", None, _rules("program-text")),
                _scope(SEQUENCE, match=r"^.{1,6}$"),
            ]},
            "program-text": {"patterns": opening(r"(?<=^.{7})", " {0,3}")},
            "free-line": {"patterns": [
                _match(rf"(?i)^(\s*)({entries})(\s*)(\.)(.*)$", {2: "keyword.other.paragraph", 4: PERIOD, 5: ENTRY}),
                *_continued("free"),
                *opening("^", r" {0,3}|\t"),
            ]},
            "code": _rules("directive", "comment", "literal", "picture", "function", "heading", "level", "usage", "number", "word", "symbol"),
            "directive": {"patterns": [
                # >>D opens a debugging line, whose rest is program text.
                _match(r"(?i)(>>)\s*(D)(?=\s)", {1: "punctuation.definition.directive", 2: "keyword.control.directive"}),
                _match(rf"(?i)(>>)\s*(?:({_any(w['directives'])}){AFTER})?(.*)$",
                       {1: "punctuation.definition.directive", 2: "keyword.control.directive",
                        3: _rules("comment", "literal", "number", "word", "symbol")}, name="meta.preprocessor.cobol"),
            ]},
            "comment": _scope("comment.line.floating", match=r"\*>.*$"),
            "literal": {"patterns": [
                *_literals("BX", ".boolean"), *_literals("NX", ".national"), *_literals("X", ".hexadecimal"), *_literals("B", ".boolean"),
                *_literals("N", ".national"), *_literals("", ""),
            ]},
            # The next piece of a literal, at the first text of a line.
            **{f"{kind}-continued": _match(
                r"(?:(?<=^.{7})|^)\s*(\"|')((?:(?!\1).|\1\1)*)(\1|$)",
                {1: "punctuation.definition.string.begin", 2: {"patterns": [_scope("constant.character.escape", match="\"\"|''")]},
                 3: "punctuation.definition.string.end"}, name=f"string.quoted.double.{kind}.cobol") for kind in KINDS},
            "picture": _match(rf"(?i){BEFORE}(PICTURE|PIC)(?:(\s+)(IS))?(\s+)((?:(?!==)[^\s.,;]|[.,;](?!\s|$))+)",
                              {1: CLAUSE, 3: CLAUSE, 5: "support.type.picture"}),
            "function": {"patterns": [
                _match(rf"(?i){BEFORE}(FUNCTION)(\s+)({_any(w['functions'])}){AFTER}", {1: "keyword.other.function", 3: "support.function.intrinsic"}),
                _match(rf"(?i){BEFORE}(FUNCTION)(\s+){name}", {1: "keyword.other.function", 3: "entity.name.function.user"}),
            ]},
            "heading": {"patterns": [
                _match(rf"(?i){BEFORE}({_any(w['divisions'])})(\s+)(DIVISION){AFTER}", {1: "keyword.other.division", 3: "keyword.other.division"}),
                _match(rf"(?i){BEFORE}({_any(w['sections'])})(\s+)(SECTION){AFTER}", {1: "keyword.other.section", 3: "keyword.other.section"}),
                _match(rf"(?i){BEFORE}({_any(w['identifications'])})(\s*)(\.)(\s*){name}",
                       {1: "keyword.other.paragraph", 3: PERIOD, 5: "entity.name.type.program"}),
                _match(rf"(?i){BEFORE}(END)(\s+)({_any(i.removesuffix('-ID') for i in w['identifications'])})(\s+){name}",
                       {1: "keyword.other.division", 3: "keyword.other.division", 5: "entity.name.type.program"}),
            ]},
            # A data description entry after another one on its line.
            "level": _match(rf"(?i)(?<=\.\s)(\s*){level}", level_scopes),
            # DISPLAY after USAGE is a phrase of the clause and no statement.
            "usage": _match(rf"(?i){BEFORE}(USAGE)(?:(\s+)(IS))?(\s+)({keyword})", {1: CLAUSE, 3: CLAUSE, 5: "storage.type.usage"}),
            "number": _scope("constant.numeric", match=r"(?i)(?<![\p{L}\p{M}\p{N}_)-])[+-]?(?:[0-9]+(?:[.,][0-9]+)?|[.,][0-9]+)"
                                                       rf"(?:E[+-]?[0-9]+(?:[.,][0-9]+)?)?{AFTER}"),
            # One expression, whose groups are the classes: the engine then looks for the next word once and not once for each class.
            "word": _match(rf"(?i){BEFORE}(?:(?:(ALL)(?=\s+(?:[BNX]{{0,2}}[\"']|{_any(w['figurative'])}{AFTER}))|({_any(w['figurative'])})"
                           rf"|({_any(w['statements'])})|({_any(w['reserved'])})|({_any(w['context'])})){AFTER}|({NAME}))",
                           {1: FIGURATIVE, 2: FIGURATIVE, 3: "keyword.control.statement", 4: CLAUSE, 5: "keyword.other.context", 6: "variable.other"}),
            "symbol": {"patterns": [
                _scope("punctuation.definition.pseudo-text", match="=="),
                _scope("keyword.operator", match=r"\*\*|<=|>=|<>|::|[+*/=<>&-]"),
                _scope(PERIOD, match=r"\."),
                _scope("punctuation.separator", match="[,;:]"),
                _scope("punctuation.section.parens", match="[()]"),
            ]},
        },
    }


def rendered() -> str:
    return json.dumps(grammar(), indent=2, ensure_ascii=False) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--write", action="store_true")
    group.add_argument("--check", action="store_true")
    args = parser.parse_args()
    path, text = REPO / GRAMMAR, rendered()
    if args.write:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8", newline="\n")
        print(f"{GRAMMAR}: written")
        return 0
    if not path.is_file() or path.read_text(encoding="utf-8") != text:
        print(f"{GRAMMAR} is not what its sources yield: run python scripts/vscode/grammar.py --write")
        return 1
    print(f"{GRAMMAR}: current")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
