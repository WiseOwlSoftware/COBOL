#!/usr/bin/env python3
"""The two digests a reading stands on: of a rule's text and of a test (DESIGN-conformance-suite.md section 6.1.1).

A reading (`readings.py`) says which parts of one rule text one test shows. It holds for as long as both are what the reader
read, so it names each by a digest, and this module is the one place that computes them.

  rule_digest(kind, text)   of the catalog's text of the rule, normalised, with its kind. Two editions that print a rule in the same
                            words share it, wherever they number the rule; a changed word is another digest. It is not the inventory's
                            `rule-digest` (`inventory_view.rule_digest`), which is of the raw text of one row.
  test_digest(case, read)   of the program, every expected output of it and every file it declares (`files`, a named library's text,
                            `stdin`, the expected content of its output file). Of its header the fields that say only WHERE the
                            test is judged (`rules`, `accept`, `portable` and the editions of `flag`) are left out: a test that is
                            cleared, claims another rule or is placed at another edition shows what it showed.
"""
from __future__ import annotations

import hashlib
import re
import unicodedata
from typing import Any, Callable

#: The hexadecimal digits of a digest: the name of a reading's file and the value a pair states.
LENGTH = 16
DIGEST = re.compile(rf"[0-9a-f]{{{LENGTH}}}")

_TAG = re.compile(r"</?[a-zA-Z][^>]*>")
#: A Markdown escape: the backslash before a punctuation character is the transcription's, not the standard's.
_ESCAPE = re.compile(r"\\(?=[^\w\s])")
#: Typography that varies between the transcriptions and carries no meaning.
_PLAIN = str.maketrans({"\u2018": "'", "\u2019": "'", "\u201c": '"', "\u201d": '"', "\u2010": "-", "\u2011": "-",
                        "\u2013": "-", "\u2014": "-", "\u2212": "-"})
#: The box the 1985 text draws beside the language elements of a module's higher level: a mark on the page, no part of the rule.
_BOX = "\u2551"
#: The one kind whose markup is its content: in a general format an underlined word is a keyword, and the lines are brackets.
_NOTATION_KIND = "FMT"

#: The header fields that say where a test is judged and which rules it claims, never what its program does.
_PLACEMENT = frozenset({"rules", "accept", "portable"})
_OPEN, _CLOSE = "*>--- conformance-case", "*>---"
_FIELD = re.compile(r"^(?P<name>[a-z][a-z-]*):(?P<value>.*)$")
_FLAG_AT = re.compile(r"\bat:\s*(?:\{[^}]*\}|\[[^\]]*\]|[^,}]+)")


def normalised(kind: str, text: str) -> str:
    """`text` without its markup and typography, whitespace as one space. A general format keeps its markup and its lines'
    characters: they are the notation (which words are keywords, what is a choice and what an option)."""
    text = unicodedata.normalize("NFKC", text).translate(_PLAIN)
    if kind != _NOTATION_KIND:
        text = _ESCAPE.sub("", _TAG.sub("", text)).replace(_BOX, "")
    return " ".join(text.split())


def rule_digest(kind: str, text: str) -> str:
    return _digest([(kind, normalised(kind, text).encode("utf-8"))])


def program_text(text: str) -> str:
    """A test's program as its digest reads it: the metadata block's fields that state what the test does, one a line, then every
    line below the block."""
    lines = text.split("\n")
    opened = next((i for i, ln in enumerate(lines) if ln.strip() == _OPEN), None)
    if opened is None:
        return text
    closed = next((i for i in range(opened + 1, len(lines)) if lines[i].strip() == _CLOSE), None)
    if closed is None:
        return text
    fields: list[str] = []
    for raw in lines[opened + 1:closed]:
        words = " ".join(raw.strip().removeprefix("*>").split())
        if _FIELD.match(words) and not raw.strip().removeprefix("*>").startswith("  "):
            fields.append(words)
        elif fields:
            fields[-1] += " " + words   # a line indented past a field's name continues the field above it
    kept = [f for f in fields if _FIELD.match(f)["name"] not in _PLACEMENT]
    kept = [_FLAG_AT.sub("at", f) if f.startswith("flag:") else f for f in kept]
    return "\n".join([*lines[:opened], *kept, *lines[closed + 1:]])


def test_digest(case: Any, read: Callable[[Any], bytes | None]) -> str:
    """The digest of `case`; `read` gives the bytes of a file by its path relative to the suite, None for one that is not there."""
    beside = case.path.parent
    declared = [*case.files, *filter(None, [case.stdin, case.output_file[1] if case.output_file else None])]
    paths = {case.path, *case.outputs.values(), *(beside / name for name in declared)}
    parts: list[tuple[str, bytes]] = []
    for path in sorted(paths):
        content = read(path)
        if path == case.path and content is not None:
            content = program_text(content.decode("utf-8")).encode("utf-8")
        parts.append((path.relative_to(beside).as_posix(), b"\0absent" if content is None else content))
    return _digest(parts)


def _digest(parts: list[tuple[str, bytes]]) -> str:
    """Each part by its name and its length, so no two different lists of parts read as one."""
    h = hashlib.sha256()
    for name, content in parts:
        h.update(f"{name}\0{len(content)}\0".encode("utf-8") + content)
    return h.hexdigest()[:LENGTH]
