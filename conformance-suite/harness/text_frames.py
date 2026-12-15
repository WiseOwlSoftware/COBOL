#!/usr/bin/env python3
"""What the compiler reads from the test's text before the parse, as the coverage measure's nodes (DESIGN-conformance-suite.md
section 3.4).

COPY and REPLACE are text manipulation: the compiler reads each statement and removes it from the text it parses (§1985:XII.2,
§1985:XII.3), so no parse node holds its words and `cobol points-batch` cannot print it. The reference-format conversion discards
a comment-entry (§1985:VI.3.2.1.2) and writes the paragraph's period itself, so the parse of the Identification Division
holds no entry whether the program wrote one or not. The measure reads both from the test's own text instead, with the one
reading of reference format, comments, continuation and literals the suite's generator holds (`cobol_text`), each as the
token stream the matcher takes of a parse node (`coverage.Token`): the statements the test writes, in the order it writes them,
and each Identification Division with a `commentEntry` placeholder after the header of every comment-entry paragraph that writes
an entry, one per line of the entry. A COPY or REPLACE inside a comment, in a comment-entry or after a compiler directive on its
line is no statement (`cobol_text.read_lines`).

The operand a format prints as `==pseudo-text-1==` is one `pseudo-text` placeholder, whatever text it holds. An operand of a
REPLACING phrase or a REPLACE statement is the `word-1` of the format when it is one word, a `literal-1` when it is a literal, and an
`identifier-1` when the operand is a qualified, subscripted or reference-modified name, which a lone word cannot be told from.
"""
from __future__ import annotations

import sys
from pathlib import Path
from typing import Iterable

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import cobol_text  # noqa: E402  (this directory's: the reference format, tokens, COPY and REPLACE text)

#: A token as the coverage matcher takes it: `(text, kind)`.
Token = tuple[str, str]

COPY, REPLACE = "copyStatement", "replaceStatement"
IDENTIFICATION_DIVISION, DATE_COMPILED_PARAGRAPH = "identificationDivisionText", "dateCompiledParagraphText"
#: The frames this module reads: `coverage.TEXT_FRAMES` is these.
FRAMES = (COPY, REPLACE, IDENTIFICATION_DIVISION, DATE_COMPILED_PARAGRAPH)
#: The paragraphs of the Identification Division whose body is a comment-entry (§1985:VI.3.2.1.1).
COMMENT_PARAGRAPHS = frozenset({"AUTHOR", "INSTALLATION", "DATE-WRITTEN", "DATE-COMPILED", "SECURITY"})
#: A division header's first word, which ends the division before it.
DIVISION_HEADERS = frozenset({"IDENTIFICATION", "ID", "ENVIRONMENT", "DATA", "PROCEDURE"})
#: The words that join the operands of a COPY statement and of its REPLACING phrase.
_JOINERS = frozenset({"OF", "IN", "REPLACING", "BY", "SUPPRESS", "OFF"})


def _word(token: cobol_text.Token) -> Token:
    """A word the statement itself prints: its text, as a reserved word of the matcher."""
    return (token.upper, "kw")


def _name(token: cobol_text.Token) -> Token:
    """A text-name or library-name: a user word, or a literal's content."""
    return ("", "str" if token.kind == cobol_text.ALPHANUMERIC else "id")


def _operand(tokens: list[cobol_text.Token], at: int, end: int) -> tuple[Token, int]:
    """The operand of a REPLACING phrase or REPLACE statement that begins at `tokens[at]`, and the index past it."""
    got = cobol_text.replacing_operand(tokens[:end], at)
    if got is None:                                       # pseudo-text never closed: the rest of the statement is its text
        return ("pseudo-text", "ph"), end
    run, after = got
    if tokens[at].kind == cobol_text.PUNCT:                    # `==`
        return ("pseudo-text", "ph"), after
    if len(run) == 1:
        one = run[0]
        if one.kind == cobol_text.ALPHANUMERIC:
            return ("", "str"), after
        if one.kind == cobol_text.NUMBER:
            return ("", "int" if one.text.isdigit() else "num"), after
        return ("", "kw"), after
    return ("dataReference", "ph"), after


def _pairs(tokens: list[cobol_text.Token], at: int, end: int, operand_next: bool) -> list[Token]:
    """The operands and the words between them from `tokens[at]` to `end`: `operand BY operand` pairs, REPLACING and OFF. The word BY
    is an operand where an operand stands (`REPLACING BY BY "B"` replaces the word BY)."""
    out: list[Token] = []
    while at < end:
        tok = tokens[at]
        if not operand_next and tok.kind == cobol_text.WORD and tok.upper in _JOINERS:
            out.append(_word(tok))
            operand_next = tok.upper in ("REPLACING", "BY")
            at += 1
            continue
        operand, at = _operand(tokens, at, end)
        out.append(operand)
        operand_next = False
    return out


def _stream(tokens: list[cobol_text.Token], at: int, end: int, verb: str) -> list[Token]:
    """The statement `tokens[at:end]` (its verb at `at`) as a token stream: a COPY statement's text-name and library-name are one
    token each, then its REPLACING phrase and a REPLACE statement's operands, as `_pairs` reads them."""
    out: list[Token] = [_word(tokens[at])]
    at += 1
    if verb == COPY and at < end:
        out.append(_name(tokens[at]))
        at += 1
        while at + 1 < end and tokens[at].kind == cobol_text.WORD and tokens[at].upper in ("OF", "IN"):
            out += [_word(tokens[at]), _name(tokens[at + 1])]
            at += 2
        return out + _pairs(tokens, at, end, operand_next=False)
    off = at < end and tokens[at].kind == cobol_text.WORD and tokens[at].upper == "OFF"
    return out + _pairs(tokens, at, end, operand_next=not off)


def statements(tokens: list[cobol_text.Token]) -> list[tuple[str, list[Token]]]:
    """Every COPY and REPLACE statement `tokens` write, in order, as `(frame, tokens)`: the frame is `copyStatement` or
    `replaceStatement`, the tokens the statement from its verb to before its separator period."""
    directive_lines = {(t.source, t.line) for t in tokens if t.kind == cobol_text.DIRECTIVE}
    out: list[tuple[str, list[Token]]] = []
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        verb = COPY if tok.upper == "COPY" else REPLACE if tok.upper == "REPLACE" else None
        if (verb is None or tok.kind != cobol_text.WORD or i + 1 >= len(tokens) or tokens[i + 1].kind == cobol_text.PERIOD
                or (tok.source, tok.line) in directive_lines):
            i += 1
            continue
        end = cobol_text.statement_end(tokens, i + 1)
        out.append((verb, _stream(tokens, i, end, verb)))
        i = end + 1
    return out


def _division_end(tokens: list[cobol_text.Token], start: int) -> int:
    """The index past the Identification Division that opens at `tokens[start]`: where the next division header, or the next
    Identification Division, begins."""
    for k in range(start + 2, len(tokens) - 1):
        if tokens[k].upper in DIVISION_HEADERS and tokens[k + 1].upper == "DIVISION":
            return k
    return len(tokens)


def _plain(token: cobol_text.Token, keywords: "set[str] | frozenset[str]") -> Token:
    """A token of a division's text as the matcher takes a lexer token (`coverage.token_of`)."""
    if token.kind == cobol_text.WORD:
        return (token.upper, "kw") if token.upper in keywords else ("", "id")
    if token.kind == cobol_text.NUMBER:
        return ("", "int" if token.text.isdigit() else "num")
    if token.kind == cobol_text.PUNCT:
        return (token.text, "kw")
    return ("", "str")


def identification(tokens: list[cobol_text.Token], entries: dict[int, int],
                   keywords: "set[str] | frozenset[str]") -> list[tuple[str, list[Token]]]:
    """Each Identification Division the tokens write, and each DATE-COMPILED paragraph in it, as `(frame, tokens)`: the words of
    the text with a `commentEntry` placeholder per line of comment-entry after the header of a paragraph that writes one
    (`entries`: the header's line -> its lines of entry, `cobol_text.SourceLine.entry`)."""
    out: list[tuple[str, list[Token]]] = []
    i = 0
    while i + 1 < len(tokens):
        if tokens[i].upper not in ("IDENTIFICATION", "ID") or tokens[i + 1].upper != "DIVISION":
            i += 1
            continue
        end = _division_end(tokens, i)
        division: list[Token] = []
        for t in tokens[i:end]:
            if t.kind == cobol_text.PERIOD:
                continue
            division.append(_plain(t, keywords))
            if t.kind == cobol_text.WORD and t.upper in COMMENT_PARAGRAPHS:
                entry = [("commentEntry", "ph")] * entries.get(t.line, 0)
                division += entry
                if t.upper == "DATE-COMPILED":
                    out.append((DATE_COMPILED_PARAGRAPH, [(t.upper, "kw"), *entry]))
        out.append((IDENTIFICATION_DIVISION, division))
        i = end
    return out


def nodes(text: str, source_format: str, keywords: "set[str] | frozenset[str]") -> list[tuple[str, list[Token]]]:
    """Every node of `TEXT_FRAMES` the text writes: its COPY and REPLACE statements and its Identification Divisions, in order."""
    lines = cobol_text.read_lines(text, source_format)
    tokens = cobol_text.tokenize(lines)
    entries = {line.number: line.entry for line in lines if line.entry}
    return statements(tokens) + identification(tokens, entries, keywords)


def nodes_of(path: Path, source_format: str, keywords: "set[str] | frozenset[str]") -> list[tuple[str, list[Token]]]:
    """`nodes` of the file at `path`."""
    return nodes(cobol_text.decode(path.read_bytes()), source_format, keywords)
