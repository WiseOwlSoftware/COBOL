#!/usr/bin/env python3
"""The readings: what a reader found each cleared test to show of the text of a rule it claims (DESIGN-conformance-suite.md section 6.1.1).

    python conformance-suite/harness/readings.py record FILE...   # record the readings of JSON-lines files, all or none
    python conformance-suite/harness/readings.py prune            # delete the pairs and files whose test or rule text has changed

`conformance-suite/readings/<rule-digest>.json` holds the readings of one rule TEXT, whichever rows and editions carry it:

    {"rule-digest": "...",
     "parts": [{"id": "rule", "text": "the whole rule", "observable": "yes", "restricts": "no"}],
     "pairs": [{"test": "<test id>", "test-digest": "...", "shows": ["rule"], "how": "read", "reader": "..."}]}

  part   `id`; `text`, the words of the rule it stands for; `observable`: `yes`, `implementor` (what a program shows of it is the
         implementor's choice) or `no`, the last two with the `clause` that says so and its `quote`; `restricts`: `yes` when it
         forbids or requires a form of the source text, so that only a refused program shows it, `no` when it permits, defines or
         has an effect; `distinguishable: no`, only on a part that restricts, when the source text does not show the violation (a
         value at execution, another program, a limit the implementor sets), with the `clause` and `quote` that say so: 1985 asks
         no compiler to flag it (EXTENSIONS_ONLY); `open-at`, only on an observable part, the editions or rows where no program shows it,
         though the same text at another edition is shown by one, with the `clause` and `quote` of such an edition and the
         `reason`; `reason`, optional beside every other `clause` and `quote`, why they leave the part open: a person reads it,
         and no count does. A rule nobody divided has one part, WHOLE.
  pair   one test's reading: `shows`, the parts it shows (none: it was read and shows nothing of the rule); `how`: `read`,
         `mutation` (a changed copy was run) or `screen:<name>@<version>` (a script's verdict, which may only say that nothing is
         shown); `reader`, who read it; `places`, only where one test claims several rows of this one text at an edition (the
         argument rule two functions print alike): how many of them were read. It counts only where the test claims no more.

No row id, edition or date is stored: a row's readings are found through the digests (`reading_digests.py`), so an edited test,
expected output or rule text makes the reading stale with nobody touching the file. `strength.py` counts them. `problems` is what
`generate.py --check` refuses: a malformed file, never a stale one.

A line of a file given to `record` is one reading of one row at one edition:

    {"edition": "2002", "row": "2002-SR-7.1.2.3-1", "test": "<test id>", "shows": ["rule"] | "all" | [], "how": "read",
     "reader": "opus", "parts": [...]}

`parts` divides the rule, or says that it restricts nothing, and may stand on a line of its own without a test; `shows: "all"` is
every observable part; `test-digest`, optional, is the digest of the test as it was read, and refuses the line when the test has
changed since; `note`, optional, is what the reader wrote for a person, and is not kept. The readings of one text by one test at several rows or editions are one pair, which shows what each of them says.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections.abc import Callable, Iterable
from dataclasses import dataclass, replace
from functools import cached_property
from pathlib import Path
from typing import Any

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
_ID = re.compile(r"^\s*\*>\s*id:\s*(\S+)", re.M)
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(SUITE.parent / "scripts" / "spec"))
sys.path.append(str(SUITE.parent / "scripts"))  # scripts/, for standard_streams
import citation  # noqa: E402  (scripts/spec: the one grammar of a citation)
import config  # noqa: E402  (this directory's: the one reader of a directory of one record per file)
import reading_digests  # noqa: E402  (this directory's: the digests a reading names)
from standard_streams import ensure_utf8  # noqa: E402

DIRECTORY = "readings"
OBSERVABLE = ("yes", "implementor", "no")
YES_NO = ("yes", "no")
#: The one part of a rule nobody divided.
WHOLE = "rule"
WHOLE_TEXT = "the whole rule"
#: `shows` of a line given to `record`: every observable part.
ALL = "all"
READ_HOW = ("read", "mutation")
SCREEN = re.compile(r"screen:[a-z][a-z0-9-]*@[0-9]+")
PART_ID = re.compile(r"[a-z0-9][a-z0-9-]*")
_FILE_KEYS = {"rule-digest", "parts", "pairs"}
_PART_KEYS = ({"id", "text", "observable", "restricts"}, {"distinguishable", "open-at", "clause", "quote", "reason"})
_PAIR_KEYS = ({"test", "test-digest", "shows", "how", "reader"}, {"places"})
_LINE_KEYS = ({"edition", "row"}, {"parts", "test", "shows", "how", "reader", "test-digest", "note"})
#: The edition that asks for a flag of a violation only as an extension the compiler includes, "required to flag only extensions that
#: are syntactically distinguishable" (§1985:I.1.5.2.5.2): where the source text does not show the violation, no refusal is owed and
#: an accepted test of the legal form shows the restriction, as far as a program can. The later texts require a mechanism "to indicate
#: violations of the general formats and the explicit syntax rules of standard COBOL" (§2002:3.1.1, §2014:3.2.1, §2023:4.2.2).
EXTENSIONS_ONLY = frozenset({"85"})


@dataclass(frozen=True)
class Part:
    id: str
    text: str
    observable: str
    restricts: bool
    clause: str | None = None
    quote: str | None = None
    #: of a part that restricts: does the source text show the violation?
    distinguishable: bool = True
    #: why the clause leaves the part open, for a person
    reason: str | None = None
    #: of an observable part: the editions whose text leaves no program that shows it, or the single rows where another rule of the same
    #: statement does (rules of two statements that read alike have one digest and one reading)
    open_at: tuple[str, ...] = ()

    def owes_refusal(self, edition: str) -> bool:
        """Does only a program `edition` refuses show the part (section 3.2)?"""
        return self.restricts and (self.distinguishable or edition not in EXTENSIONS_ONLY)

    def as_json(self) -> dict[str, Any]:
        out = {"id": self.id, "text": self.text, "observable": self.observable, "restricts": "yes" if self.restricts else "no"}
        out |= {} if self.distinguishable else {"distinguishable": "no"}
        out |= {"open-at": list(self.open_at)} if self.open_at else {}
        return out | {k: v for k, v in (("clause", self.clause), ("quote", self.quote), ("reason", self.reason)) if v is not None}


@dataclass(frozen=True)
class Pair:
    test: str
    test_digest: str
    shows: tuple[str, ...]
    how: str
    reader: str
    places: int = 1

    def as_json(self) -> dict[str, Any]:
        out = {"test": self.test, "test-digest": self.test_digest, "shows": list(self.shows), "how": self.how, "reader": self.reader}
        return out | ({"places": self.places} if self.places > 1 else {})


@dataclass(frozen=True)
class Reading:
    """The readings of one rule text."""
    parts: tuple[Part, ...]
    pairs: tuple[Pair, ...] = ()

    @property
    def observable(self) -> tuple[Part, ...]:
        return tuple(p for p in self.parts if p.observable == "yes")

    def owed_at(self, edition: str, row: str = "") -> tuple[Part, ...]:
        """The parts the suite of `edition` owes `row` a test of: the observable ones neither the edition nor the row leaves open."""
        return tuple(p for p in self.observable if edition not in p.open_at and row not in p.open_at)

    def as_json(self, digest: str) -> dict[str, Any]:
        return {"rule-digest": digest, "parts": [p.as_json() for p in self.parts],
                "pairs": [p.as_json() for p in sorted(self.pairs, key=lambda p: p.test)]}


def whole(restricts: bool) -> tuple[Part, ...]:
    """The parts of a rule nobody divided."""
    return (Part(WHOLE, WHOLE_TEXT, "yes", restricts),)


# ── reading and refusing ─────────────────────────────────────────────────────────────────────────────────────────────

def _keys(what: str, entry: Any, required: set[str], optional: Iterable[str] = ()) -> list[str]:
    if not isinstance(entry, dict):
        return [f"{what} is a JSON object, not {entry!r}"]
    out = [f"{what} states no {', '.join(sorted(missing))}"] if (missing := required - set(entry)) else []
    unknown = set(entry) - required - set(optional)
    return out + ([f"{what} has the unknown key {', '.join(sorted(unknown))}"] if unknown else [])


def _is_text(value: Any) -> bool:
    return isinstance(value, str) and bool(value.strip())


def _year_of(place: str) -> str:
    """The year in a citation of the text of `place`, an edition (`85`, `2014`) or a row (`2014-SR-14.9.47.2-11`; one of 2023 has no year)."""
    if place in ("85", "1985"):
        return "1985"
    head = place.partition("-")[0]
    return head if head.isdigit() else "2023"


def _open_at_problems(what: str, raw: dict[str, Any]) -> list[str]:
    """Why the `open-at` of a part is refused; its clause and quote are judged with those of every part left open."""
    bad, editions = [], raw["open-at"]
    if raw["observable"] != "yes" or "distinguishable" in raw:
        bad.append(f"{what}: open-at is stated only on an observable part, and not beside `distinguishable`")
    if not isinstance(editions, list) or not editions or not all(_is_text(e) for e in editions):
        bad.append(f"{what}: open-at is a list of one edition or row, or more")
    elif _is_text(raw.get("clause")) and not raw["clause"].startswith(tuple(f"§{_year_of(e)}:" for e in editions)):
        bad.append(f"{what}: its clause is of no edition of its open-at")
    if not _is_text(raw.get("reason")):
        bad.append(f"{what}: open-at takes a reason")
    return bad


def parse_part(raw: Any) -> tuple[Part | None, list[str]]:
    """The part `raw` states, None beside the problems when it is malformed."""
    what = f"part {raw['id']!r}" if isinstance(raw, dict) and "id" in raw else "a part"
    bad = _keys(what, raw, *_PART_KEYS)
    if bad:
        return None, bad
    if not isinstance(raw["id"], str) or not PART_ID.fullmatch(raw["id"]):
        bad.append(f"{what}: an id is lower-case letters, digits and hyphens")
    if not _is_text(raw["text"]):
        bad.append(f"{what} states no text")
    if raw["observable"] not in OBSERVABLE:
        bad.append(f"{what}: observable is {', '.join(OBSERVABLE)}, not {raw['observable']!r}")
    if "distinguishable" in raw and (raw["distinguishable"] != "no" or raw["restricts"] != "yes" or raw["observable"] != "yes"):
        bad.append(f"{what}: distinguishable is stated only as `no`, on an observable part that restricts")
    if "open-at" in raw:
        bad += _open_at_problems(what, raw)
    opened = ("distinguishable: no" if "distinguishable" in raw else "open-at" if "open-at" in raw
              else f"observable: {raw['observable']}")
    if opened == "observable: yes":
        if "clause" in raw or "quote" in raw:
            bad.append(f"{what} is observable, so it cites no clause that leaves it open")
        if "reason" in raw:
            bad.append(f"{what} is observable, so it states no reason why it is open")
    elif raw["observable"] in OBSERVABLE:
        if not _is_text(raw.get("clause")) or not _is_text(raw.get("quote")):
            bad.append(f"{what} is `{opened}` with no `clause` and `quote` that say so")
        else:
            try:
                citation.parse(raw["clause"])
            except citation.CitationError as e:
                bad.append(f"{what}: {e}")
        if "reason" in raw and not _is_text(raw["reason"]):
            bad.append(f"{what}: its reason is a text")
    if raw["restricts"] not in YES_NO:
        bad.append(f"{what}: restricts is yes or no, not {raw['restricts']!r}")
    if bad:
        return None, bad
    return Part(raw["id"], raw["text"], raw["observable"], raw["restricts"] == "yes", raw.get("clause"), raw.get("quote"),
                "distinguishable" not in raw, raw.get("reason"), tuple(raw.get("open-at", ()))), []


def parse_parts(raw: Any) -> tuple[tuple[Part, ...], list[str]]:
    if not isinstance(raw, list) or not raw:
        return (), ["`parts` is a list of one part or more"]
    parts, bad = [], []
    for entry in raw:
        part, why = parse_part(entry)
        bad += why
        if part is not None:
            parts.append(part)
    ids = [p.id for p in parts]
    bad += [f"part {i!r} is defined twice" for i in sorted({i for i in ids if ids.count(i) > 1})]
    return tuple(parts), bad


def shows_problems(what: str, shows: Any, how: Any, parts: Iterable[Part]) -> list[str]:
    """Why `shows`, found by `how`, is no reading of a rule of `parts`: a part the file does not define, one no program can show, or
    a screen that says something is shown."""
    bad = []
    if not isinstance(how, str) or (how not in READ_HOW and not SCREEN.fullmatch(how)):
        bad.append(f"{what}: how is read, mutation or screen:<name>@<version>, not {how!r}")
    elif how not in READ_HOW and shows:
        bad.append(f"{what}: a screen says only that nothing is shown; a part is shown by a reading")
    if not isinstance(shows, list) or not all(isinstance(s, str) for s in shows) or len(set(shows)) != len(shows):
        return [*bad, f"{what}: shows is a list of part ids, each once, not {shows!r}"]
    defined = {p.id: p for p in parts}
    bad += [f"{what} shows part {s!r}, which the file does not define" for s in shows if s not in defined]
    return bad + [f"{what} shows part {s!r}, which is `observable: {defined[s].observable}`" for s in shows
                  if s in defined and defined[s].observable != "yes"]


def parse_pair(raw: Any, parts: Iterable[Part]) -> tuple[Pair | None, list[str]]:
    what = f"the pair of {raw['test']!r}" if isinstance(raw, dict) and "test" in raw else "a pair"
    bad = _keys(what, raw, *_PAIR_KEYS)
    if bad:
        return None, bad
    if not _is_text(raw["test"]):
        bad.append(f"{what}: test is a test id")
    if not isinstance(raw["test-digest"], str) or not reading_digests.DIGEST.fullmatch(raw["test-digest"]):
        bad.append(f"{what}: {raw['test-digest']!r} is no test digest")
    if not _is_text(raw["reader"]):
        bad.append(f"{what} names no reader")
    places = raw.get("places", 2)
    if type(places) is not int or places < 2:
        bad.append(f"{what}: places is the number of rows read, stated only from 2 on, not {places!r}")
    bad += shows_problems(what, raw["shows"], raw["how"], parts)
    if bad:
        return None, bad
    return Pair(raw["test"], raw["test-digest"], tuple(raw["shows"]), raw["how"], raw["reader"], raw.get("places", 1)), []


def parse(digest: str, raw: Any) -> tuple[Reading | None, list[str]]:
    """The readings a file named `<digest>.json` holds, None beside the problems when it is malformed."""
    if not reading_digests.DIGEST.fullmatch(digest):
        return None, [f"{digest!r} is no rule digest: a file is named by the digest of its rule text"]
    if bad := _keys("the file", raw, _FILE_KEYS):
        return None, bad
    if raw["rule-digest"] != digest:
        bad.append(f"rule-digest is {raw['rule-digest']!r}, not the digest the file is named by")
    parts, why = parse_parts(raw["parts"])
    bad += why
    if not isinstance(raw["pairs"], list):
        return None, [*bad, "`pairs` is a list"]
    pairs = []
    for entry in raw["pairs"]:
        pair, why = parse_pair(entry, parts)
        bad += why
        if pair is not None:
            pairs.append(pair)
    tests = [p.test for p in pairs]
    bad += [f"{t!r} has two pairs: a test has one reading of a text" for t in sorted({t for t in tests if tests.count(t) > 1})]
    return (None, bad) if bad else (Reading(parts, tuple(pairs)), [])


def load(root: Path) -> tuple[dict[str, Reading], list[tuple[str, str]]]:
    """Every reading of the suite at `root`, by rule digest, and the problems, each `(the file relative to root, what is wrong)`."""
    raw, bad = config.load_sidecars(root / DIRECTORY, root)
    readings: dict[str, Reading] = {}
    for digest, entry in raw.items():
        reading, why = parse(digest, entry)
        bad += [(f"{DIRECTORY}/{digest}.json", w) for w in why]
        if reading is not None:
            readings[digest] = reading
    return readings, bad


def beyond(parts: Iterable[Part], shows: Iterable[str], case: Any) -> list[str]:
    """The restricting parts of `shows` the test cannot show: no edition refuses it, and none that owes no refusal of the part
    accepts it."""
    if case.flag is not None and case.flag.refused_at:
        return []
    return [p.id for p in parts if p.restricts and p.id in shows and all(p.owes_refusal(e) for e in case.accept)]


def problems(root: Path, cases: Iterable[Any]) -> list[tuple[str, str]]:
    """What `generate.py` refuses: a malformed file, a pair naming a test that does not exist, a restriction shown by a test that
    is refused nowhere. A stale digest is no problem: it is counted (strength.py)."""
    readings, bad = load(root)
    by_id = {c.test_id: c for c in cases} if readings else {}
    for digest, reading in readings.items():
        rel = f"{DIRECTORY}/{digest}.json"
        for pair in reading.pairs:
            if (case := by_id.get(pair.test)) is None:
                bad.append((rel, f"names the test {pair.test!r}, which does not exist: `readings.py prune` deletes its reading"))
            elif claimed := beyond(reading.parts, pair.shows, case):
                bad.append((rel, f"{pair.test!r} shows the restriction {', '.join(claimed)}, but no edition flags the test: a "
                                 f"restriction is shown by a refused program"))
    return bad


# ── recording ────────────────────────────────────────────────────────────────────────────────────────────────────────

@dataclass(frozen=True)
class Claims:
    """What one edition's catalog asks of the readings: the digest of each row's rule text, and the cleared tests that claim each
    row a cleared test witnesses (strength.py makes it)."""
    digest: dict[str, str]
    tests: dict[str, tuple[Any, ...]]

    @cached_property
    def places(self) -> dict[tuple[str, str], int]:
        """(rule digest, test id) -> how many rows of that text the test claims."""
        out: dict[tuple[str, str], int] = {}
        for row, tests in self.tests.items():
            for c in tests:
                key = (self.digest[row], c.test_id)
                out[key] = out.get(key, 0) + 1
        return out


@dataclass
class _Read:
    """The readings of one text by one test, gathered over the lines that give them."""
    case: Any
    shows: set[str]
    how: str
    reader: str
    #: the (edition, row) of each line
    rows: set[tuple[str, str]]


def _divided(given: Any, known: Reading | None, restricts: bool) -> tuple[Reading | None, list[str]]:
    """`known` (or a new reading) divided into the parts a line gives. A part that does not say whether it restricts takes the rule's
    answer where it is the only part; where the rule restricts and has several, each says it. Pairs that show the whole of an
    undivided rule show each part of it, unless the division keeps the whole as a part and adds a case to it: the added case
    was not read. Any other pair must fit the new parts."""
    if not isinstance(given, list) or not all(isinstance(p, dict) for p in given):
        return None, ["`parts` is a list of parts, each a JSON object"]
    if restricts and len(given) > 1 and any("restricts" not in p for p in given):
        return None, ["the rule restricts the source text: each of its parts says `restricts`, yes or no"]
    parts, bad = parse_parts([{"observable": "yes", "restricts": "yes" if restricts else "no", **p} for p in given])
    if bad:
        return None, bad
    pairs = known.pairs if known else ()
    observable = tuple(p.id for p in parts if p.observable == "yes")
    if known is not None and [p.id for p in known.parts] == [WHOLE] and WHOLE not in {p.id for p in parts}:
        pairs = tuple(replace(p, shows=observable) if p.shows == (WHOLE,) else p for p in pairs)
    if unfit := sorted(p.test for p in pairs if not set(p.shows) <= set(observable)):
        return None, [f"the readings of {', '.join(unfit)} are of other parts: delete them and read those tests again with these"]
    return Reading(parts, pairs), []


class Recorder:
    """The readings a list of lines changes. `refused` holds the refusals (the caller then writes nothing) and `notes` what the
    writer of the lines should know."""

    def __init__(self, readings: dict[str, Reading], claims: dict[str, Claims], restricts: Callable[[str], bool],
                 digest_of: Callable[[Any], str]) -> None:
        self.readings, self.claims, self.restricts, self.digest_of = readings, claims, restricts, digest_of
        self.changed: dict[str, Reading] = {}
        self.refused: list[str] = []
        self._refusals: list[tuple[str, str]] = []
        self.notes: list[str] = []
        #: digest -> the place of the line that divides the rule, and its parts; the digests of a division refused
        self._divisions: dict[str, tuple[str, Any]] = {}
        self._undivided: set[str] = set()
        self._read: dict[tuple[str, str], _Read] = {}

    def record(self, lines: Iterable[tuple[str, Any]]) -> None:
        """Take every line, `(its place, for a message; its JSON)`: the divisions first, since a reading names their parts. Every line that
        is refused is named with all its reasons. Where a division is refused, what the readings of its rule show is not judged: the
        parts they name are its parts."""
        lines = list(lines)
        placed = [(at, line, digest) for at, line in lines if (digest := self._digest_of_line(at, line)) is not None]
        for at, line, digest in placed:
            if "parts" in line:
                if whys := self._divide(at, line, digest):
                    self._undivided.add(digest)
                    self._refuse(at, whys)
        for at, line, digest in placed:
            if "test" in line:
                self._refuse(at, self._take(at, line, digest))
        for (digest, test), got in self._read.items():
            self._pair(digest, test, got)
        for digest in self._undivided:
            self.changed.pop(digest, None)
        order = {at: n for n, (at, _) in enumerate(lines)}
        self.refused = [f"{at}: {why}" for at, why in sorted(self._refusals, key=lambda refusal: order[refusal[0]])]

    def _refuse(self, at: str, whys: Iterable[str]) -> None:
        self._refusals.extend((at, why) for why in whys)

    def _digest_of_line(self, at: str, line: Any) -> str | None:
        """The digest of the rule text the line reads, None for a line refused as malformed or as naming no row."""
        whys = _keys("a reading", line, *_LINE_KEYS)
        if not whys and "test" not in line and "parts" not in line:
            whys = ["a reading names a `test`, or gives the rule's `parts`"]
        if not whys and not (_is_text(line["edition"]) and _is_text(line["row"])):
            whys = ["`edition` and `row` are texts"]
        if not whys and line["edition"] not in self.claims:
            whys = [f"{line['edition']!r} is no held edition ({', '.join(self.claims)})"]
        if not whys and line["row"] not in self.claims[line["edition"]].digest:
            whys = [f"{line['row']!r} is no row of the {line['edition']} catalog"]
        self._refuse(at, whys)
        return None if whys else self.claims[line["edition"]].digest[line["row"]]

    def _divide(self, at: str, line: dict[str, Any], digest: str) -> list[str]:
        first, parts = self._divisions.setdefault(digest, (at, line["parts"]))
        if parts != line["parts"]:
            return [f"{line['row']} is divided in two ways, here and at {first}: its text ({digest}) has one list of parts"]
        reading, whys = _divided(line["parts"], self.changed.get(digest, self.readings.get(digest)), self.restricts(digest))
        if reading is not None:
            self.changed[digest] = reading
        return whys

    def _take(self, at: str, line: dict[str, Any], digest: str) -> list[str]:
        edition, row, test = line["edition"], line["row"], line["test"]
        case = next((c for c in self.claims[edition].tests.get(row, ()) if c.test_id == test), None)
        if case is None:
            return [f"{test!r} is no cleared test of {row} at {edition}"]
        if line.get("test-digest", now := self.digest_of(case)) != now:
            return [f"{test!r} has changed since it was read (its digest was {line['test-digest']}, it is {now}): read it again"]
        if digest not in self.changed:
            self.changed[digest] = self.readings.get(digest) or Reading(whole(self.restricts(digest)))
        reading = self.changed[digest]
        what = f"the reading of {row} by {test!r}"
        shows = [p.id for p in reading.observable] if line.get("shows") == ALL else line.get("shows")
        divided = digest not in self._undivided
        whys = shows_problems(what, shows if divided else [], line.get("how"), reading.parts)
        if not _is_text(line.get("reader")):
            whys.append(f"{what} names no reader")
        if whys or not divided:
            return whys
        if claimed := beyond(reading.parts, shows, case):
            return [f"{what} shows the restriction {', '.join(claimed)}, but no edition flags the test: a restriction is shown by a "
                    f"refused program (where the rule only permits or defines, its `parts` say `restricts: no`)"]
        got = self._read.setdefault((digest, test), _Read(case, set(shows), line["how"], line["reader"], set()))
        if (edition, row) in got.rows:
            return [f"{what} is given twice"]
        if got.shows != set(shows):
            self.notes.append(f"{at}: {what} differs from its reading at another row of the text; the pair shows what both say")
        got.shows &= set(shows)
        got.rows.add((edition, row))
        return []

    def _pair(self, digest: str, test: str, got: _Read) -> None:
        """The one pair of the text and the test, in place of an older one."""
        editions = [e for e, _ in got.rows]
        for e in sorted(set(editions)):
            if (claimed := self.claims[e].places[digest, test]) > editions.count(e):
                self.notes.append(f"{test!r} claims {claimed} rows of one text at {e} and {editions.count(e)} of them read: the "
                                  f"reading counts there only when all {claimed} are given together")
        reading = self.changed[digest]
        pair = Pair(test, self.digest_of(got.case), tuple(p.id for p in reading.parts if p.id in got.shows), got.how, got.reader,
                    max(map(editions.count, editions)))
        self.changed[digest] = replace(reading, pairs=(*(p for p in reading.pairs if p.test != test), pair))


def pruned(readings: dict[str, Reading], rule_digests: set[str], digests: dict[str, str]) -> dict[str, Reading | None]:
    """What `prune` changes: a file whose rule text no catalog holds goes (None), and a pair whose test is gone or has changed.
    The parts stay: they are of the rule's text. `digests` is the digest of each test that exists."""
    out: dict[str, Reading | None] = {}
    for digest, reading in readings.items():
        kept = tuple(p for p in reading.pairs if digests.get(p.test) == p.test_digest)
        if digest not in rule_digests:
            out[digest] = None
        elif kept != reading.pairs:
            out[digest] = replace(reading, pairs=kept)
    return out


def without_removed(readings: dict[str, Reading], tests: set[str]) -> dict[str, Reading | None]:
    """The readings that name a test the suite does not hold, without those pairs. `prune` does this first: the generator refuses a
    tree with such a pair, so nothing that reads the suite runs before it is gone."""
    return {d: replace(r, pairs=tuple(p for p in r.pairs if p.test in tests)) for d, r in readings.items() if any(p.test not in tests for p in r.pairs)}


def test_ids(root: Path) -> set[str]:
    """The id of each case file, from its header alone."""
    return {m[1] for path in (root / "cases").rglob("*.cob") if (m := _ID.search(path.read_text("utf-8", "replace")))}


def spelled(entry: dict[str, Any]) -> str:
    """A file's text: each part and each pair on a line of its own, so two branches that read a text by different tests differ in
    whole lines."""
    def rows(items: list[dict[str, Any]]) -> str:
        return "[" + ",".join("\n  " + json.dumps(i, ensure_ascii=False) for i in items) + "]"
    return (f'{{"rule-digest": {json.dumps(entry["rule-digest"])},\n "parts": {rows(entry["parts"])},\n '
            f'"pairs": {rows(entry["pairs"])}}}\n')


def write(root: Path, changed: dict[str, Reading | None]) -> int:
    """Write each reading of `changed` to its file, and delete the file of each None. The number of files written or deleted: one that
    already says what the reading says is left alone."""
    directory, held, n = root / DIRECTORY, {f.name for f in (root / DIRECTORY).glob("*.json")}, 0
    for digest, reading in changed.items():
        path = directory / f"{digest}.json"
        if reading is None:
            path.unlink(missing_ok=True)
        else:
            text = spelled(reading.as_json(digest)).encode("utf-8")
            if path.name in held and path.read_bytes() == text:
                continue
            directory.mkdir(exist_ok=True)
            path.write_bytes(text)
        n += 1
    return n


# ── running ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def lines_of(paths: Iterable[Path]) -> list[tuple[str, Any]]:
    """Each line of the JSON-lines files with its place; a line that is no JSON is given as its text, which `record` refuses."""
    out: list[tuple[str, Any]] = []
    for path in paths:
        for n, text in enumerate(path.read_bytes().split(b"\n"), 1):   # a line ends at a line feed alone: JSON text may hold U+2028
            if text.strip():
                try:
                    out.append((f"{path}:{n}", json.loads(text)))
                except ValueError:   # no JSON, or no UTF-8
                    out.append((f"{path}:{n}", text.strip().decode("utf-8", "replace")))
    return out


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    commands = ap.add_subparsers(dest="command", required=True)
    rec = commands.add_parser("record", help="record the readings of JSON-lines files, all or none")
    rec.add_argument("files", nargs="+", type=Path, metavar="FILE")
    commands.add_parser("prune", help="delete the pairs and files whose test or rule text has changed")
    args = ap.parse_args(argv)
    if missing := [str(f) for f in getattr(args, "files", ()) if not f.is_file()]:   # before the suite is read
        ap.error(f"no file {', '.join(missing)}")
    lines = lines_of(args.files) if args.command == "record" else []
    removed = write(SUITE, without_removed(load(SUITE)[0], test_ids(SUITE))) if args.command == "prune" else 0
    import strength  # noqa: PLC0415  (strength.py counts what this module stores, so it imports this one)
    repo = strength.repository()
    if args.command == "prune":
        texts = {d for c in repo.claims.values() for d in c.digest.values()}
        read = {p.test for r in repo.readings.values() for p in r.pairs}
        n = write(SUITE, pruned(repo.readings, texts, {c.test_id: repo.digest_of(c) for c in repo.cases if c.test_id in read}))
        print(f"=== READINGS: {removed + n} file(s) pruned ===")
        return 0
    recorder = Recorder(repo.readings, repo.claims, repo.restricts, repo.digest_of)
    recorder.record(lines)
    for message in recorder.notes:
        print(f"  NOTE {message}")
    for message in recorder.refused:
        print(f"  REFUSED {message}")
    if recorder.refused:
        print(f"=== READINGS: RED - {len(recorder.refused)} refusal(s) over {len(lines)} line(s), nothing written ===")
        return 1
    print(f"=== READINGS: {len(lines)} line(s) recorded in {write(SUITE, recorder.changed)} file(s) ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
