#!/usr/bin/env python3
"""What reaches a content variant in a program (DESIGN-conformance-suite.md section 3.5, "What reaches a variant").

A variant of an edition edge (`scripts/spec/variants.py`) says a rule's content differs on the two sides. A test is affected only when
its PROGRAM writes the changed form or observes the changed effect, so each variant item names what reaches it
(`tests/version-matrix/variants/<older>-<newer>-reach.json`), one entry per item, by one of four triggers:

  points    the format points a test credits (`coverage.py`, `wiseowl/points/`): the alternative, bracket or word of a general format
            that writes the changed form. The point ids are the catalog's (`scripts/spec/data/format-points-1985.json`);
  tokens    regular expressions over the program's words (`stream`): a removed clause or a reserved word 2002 adds, a
            statement a changed effect belongs to;
  reserved  the words 2002 reserves that 1985 does not (`tests/version-matrix/reserved-words.json`), as a user-defined word;
  judged    a question only a reading of the program answers (a numeric-edited operand, the value of a LINAGE clause); the answer for each
            candidate test is a record of `<older>-<newer>-judgments.json`, with its reason, and ONE refuter attacks them together.

`points`, `tokens`, `written` and `reserved` find the candidates, any one of them reaching the item; `judged` says each candidate is decided by a
judgment, and an item with `judged` and none of the four has as candidates the tests whose rules name it. Every candidate a trigger finds is
judged: a program that names a neighbouring rule can still write the changed form, so no rule narrows a trigger's candidates. A candidate
without a judgment is pending (the class `unresolved`). `tokens` read the program after its REPLACE statements act (the text the compiler
reads); `written` reads it before, the words of a REPLACE statement among them. A token is matched whole words at a time and a stand-in
(`<A:n:text>`) is one word, so a token that reads into a stand-in closes it (`<A:3:[^>]*>`); `audit_variants.py` refuses a token no program of the suite matches. An item whose change `relaxes` is reached by no test accepted at the older edition: that test is legal
there, and a relaxation is the newer edition accepting what the older refused (`reached_by_negative`).
"""
from __future__ import annotations

import functools
import json
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Iterable, Mapping

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
import cobol_text  # noqa: E402
sys.path.insert(0, str(REPO / "scripts" / "spec"))

#: The literal and picture tokens of a program stand in the stream as one word each, so a trigger never reads a character inside one.
_STAND_IN = {cobol_text.NATIONAL: "<N>", cobol_text.BOOLEAN: "<B>", cobol_text.PERIOD: ".", cobol_text.COMMENT_TEXT: "<T>"}


_QUOTED = re.compile(r"""^[A-Za-z]*(["'])(.*)\1$""", re.S)


#: A space and an angle bracket inside a literal's text stand as visible look-alikes, so the literal stays one stream word.
_SAFE = str.maketrans({" ": "␣", "<": "‹", ">": "›"})


def _alphanumeric(text: str) -> str:
    """`<A:n:text>`: an alphanumeric literal of n characters, so a trigger reads its length or a character of it (a currency sign)."""
    m = _QUOTED.match(text)
    body = m.group(2) if m else text
    return f"<A:{len(body)}:{body.translate(_SAFE)}>"


def stream(tokens: Iterable[cobol_text.Token]) -> str:
    """The program as one line of words, upper case, a space between tokens: a word is itself, a literal or a picture is its stand-in
    (`<A:n:text>` alphanumeric of n characters, `<N>` national, `<B>` boolean, `<#:v>` numeric literal v,
    `<P:s>` picture string s, `<D:name>` a compiler directive, `<T>` its comment-text), a period is `.`, a punctuation mark is itself."""
    out = []
    for t in tokens:
        if t.kind == cobol_text.WORD:
            out.append(t.text.upper())
        elif t.kind == cobol_text.PUNCT:
            out.append(t.text)
        elif t.kind == cobol_text.ALPHANUMERIC:
            out.append(_alphanumeric(t.text))
        elif t.kind == cobol_text.NUMBER:
            out.append(f"<#:{t.text}>")
        elif t.kind == cobol_text.PICTURE:
            out.append(f"<P:{t.text.upper()}>")
        elif t.kind == cobol_text.DIRECTIVE:
            out.append(f"<D:{t.text.upper()}>")
        else:
            out.append(_STAND_IN.get(t.kind, "<?>"))
    return " ".join(out)


@dataclass(frozen=True)
class Trigger:
    """A token trigger: its pattern, and the words one of which every match of it begins with (None when the token's text does not
    name them). A program that writes none of them is not searched: most programs write the first word of few triggers."""

    pattern: re.Pattern[str]
    first: frozenset[str] | None

    def found_in(self, text: str, words: frozenset[str]) -> bool:
        """Is the trigger in the stream `text`, whose words are `words`?"""
        return (self.first is None or not self.first.isdisjoint(words)) and self.pattern.search(text) is not None


@dataclass(frozen=True)
class Spec:
    """What reaches one item: see the module text."""

    points: tuple[str, ...]
    tokens: tuple[Trigger, ...]
    written: tuple[Trigger, ...]
    reserved: bool
    judged: str | None
    why: str

    @property
    def mechanical(self) -> bool:
        return bool(self.points or self.tokens or self.written or self.reserved)


@dataclass(frozen=True)
class Judgment:
    reached: bool
    why: str


@dataclass(frozen=True)
class Reach:
    edge: str
    specs: Mapping[str, Spec]
    judgments: Mapping[str, Mapping[str, Judgment]]
    #: The words the newer edition reserves and the older does not.
    new_words: frozenset[str] = frozenset()


EMPTY = Reach("", {}, {})


def token_pattern(token: str) -> re.Pattern[str]:
    """A token trigger: the regular expression, matched where a stream word can begin and where one ends; one that opens with `^` is
    matched against the whole stream as written, for words that need not be adjacent (a lookahead for each)."""
    if token.startswith("^"):
        return re.compile(token)
    return re.compile(rf"(?<![^ ])(?:{token})(?![^ ])")


_WORDS = r"[A-Z0-9][A-Z0-9-]*"
_ONE_OF = re.compile(rf"(?:({_WORDS})|\(\?:({_WORDS}(?:\|{_WORDS})*)\))(?= |$)")
_ONLY_WORDS = re.compile(rf"{_WORDS}(?:\|{_WORDS})*")


def first_words(token: str) -> frozenset[str] | None:
    """The words one of which every match of `token` begins with, or None when its text does not name them: a token that is an
    alternation of words, or that opens with a word or a group of words and a space and has no alternation outside a group. A match
    begins where a stream word begins and the word is followed by a space or the match's end, so it is a whole word of the stream."""
    if _ONLY_WORDS.fullmatch(token):
        return frozenset(token.split("|"))
    depth = 0
    for i, ch in enumerate(token):
        if ch in "[\\":
            break   # a class or an escape may hold a parenthesis or a bar of its own: what follows is not read
        depth += (ch == "(") - (ch == ")")
        if ch == "|" and depth == 0:
            return None
    else:
        i = len(token)
    if "|" in token[i:]:
        return None
    m = _ONE_OF.match(token)
    return frozenset((m.group(1) or m.group(2)).split("|")) if m else None


def trigger(token: str) -> Trigger:
    return Trigger(token_pattern(token), first_words(token))


def parse(reach_doc: Mapping[str, Any], judgment_doc: Mapping[str, Any], new_words: frozenset[str] = frozenset()) -> Reach:
    specs = {item: Spec(points=tuple(e.get("points", ())), tokens=tuple(trigger(t) for t in e.get("tokens", ())),
                        written=tuple(trigger(t) for t in e.get("written", ())),
                        reserved=bool(e.get("reserved", False)), judged=e.get("judged"), why=e.get("why", ""))
             for item, e in reach_doc["reach"].items()}
    judgments = {test: {item: Judgment(bool(j["reached"]), str(j["why"])) for item, j in by_item.items()}
                 for test, by_item in judgment_doc["judgments"].items()}
    return Reach(str(reach_doc["edge"]), specs, judgments, new_words)


def paths(edge: str) -> tuple[Path, Path]:
    """The reach file and the judgments file of `edge`, as the schema's `variants.edges` names them."""
    import inventory_schema  # noqa: PLC0415
    spec = inventory_schema.load_schema().variants["edges"][edge]
    return REPO / spec["reach"], REPO / spec["judgments"]


def newly_reserved(older: str = "85", newer: str = "2002") -> frozenset[str]:
    """The words reserved at `newer` and not at `older`: `reserved-words.json`, `r<edition>` flags."""
    rows = json.loads((REPO / "tests" / "version-matrix" / "reserved-words.json").read_text(encoding="utf-8"))["words"]
    return frozenset(r["word"] for r in rows if r.get(f"r{newer}") and not r.get(f"r{older}"))


def load(edge: str = "85|2002") -> Reach:
    reach_path, judgment_path = paths(edge)
    older, _, newer = edge.partition("|")
    return parse(json.loads(reach_path.read_text(encoding="utf-8")), json.loads(judgment_path.read_text(encoding="utf-8")),
                 newly_reserved(older, newer))


CATALOG = REPO / "scripts" / "spec" / "data" / "format-points-1985.json"
POINTS = REPO / "conformance-suite" / "wiseowl" / "points"


def credited(edition: str = "85") -> dict[str, frozenset[str]]:
    """Each test's credited point ids at `edition`: the ranges of `wiseowl/points/<test id>.json` (as `coverage.py --record` wrote them)
    read against the catalog's point order, a point's number being its place in that order (`coverage.numbered`)."""
    data = json.loads(CATALOG.read_text(encoding="utf-8"))
    ids = [p["id"] for fmts in data["rows"].values() for f in fmts for p in f["points"]]
    out: dict[str, frozenset[str]] = {}
    for path in POINTS.glob("*.json"):
        record = json.loads(path.read_text(encoding="utf-8")).get(edition)
        if record is None:
            continue
        numbers: list[int] = []
        for part in filter(None, record["points"].split(",")):
            lo, _, hi = part.partition("-")
            numbers.extend(range(int(lo), int(hi or lo) + 1))
        out[path.stem] = frozenset(ids[n] for n in numbers)
    return out


def reached(spec: Spec, stream_text: str, written_text: str, points: frozenset[str], new_words: frozenset[str]) -> bool:
    """Does the program (its `stream`, its `written` text and the points it credits) write what `spec` names? False when `spec` names
    nothing mechanical."""
    return (not points.isdisjoint(spec.points) or any(t.found_in(stream_text, words_of(stream_text)) for t in spec.tokens)
            or any(t.found_in(written_text, words_of(written_text)) for t in spec.written)
            or (spec.reserved and not new_words.isdisjoint(words_of(stream_text))))


@functools.lru_cache(maxsize=4)
def words_of(stream_text: str) -> frozenset[str]:
    """The words of a stream. Every item of an edge is asked of one program in turn, so the last few are kept."""
    return frozenset(stream_text.split(" "))


def verdict(item_id: str, test_id: str, spec: Spec, stream_text: str, written_text: str, points: frozenset[str],
            new_words: frozenset[str], rule_hit: bool, judgments: Mapping[str, Mapping[str, Judgment]]) -> bool | None:
    """Is item `item_id` reached by test `test_id`: True, False, or None when it is a candidate no judgment has decided."""
    if spec.mechanical:
        if not reached(spec, stream_text, written_text, points, new_words):
            return False
    elif not rule_hit:
        return False
    if spec.judged is None:
        return True
    decided = judgments.get(test_id, {}).get(item_id)
    return None if decided is None else decided.reached
