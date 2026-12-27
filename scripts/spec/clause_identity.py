#!/usr/bin/env python3
"""IS A CLAUSE OF ONE EDITION THE CLAUSE OF ANOTHER? The one answer, which a disposition carried by identity rests on
(`import_dispositions.py --carry`) and the dispositions audit asks again (`text_units.same_as_refusal`).

A title alone never decides it: §2014:8.8.4.1.1.6.1 and §2014:8.8.4.1.1.8.1 are both headed "Standard comparison", one of
alphanumeric and one of national operands, and both print the same first sentence. Two clauses with the same SUBJECT
(`subject`: the title, or for a title every construct has, its parent's with it) are candidates, ranked by what they share:

  PATH      the titles from the division down to the clause are the same;
  LEVEL     one path is the other with levels left out (2023 has no "Character-strings" above "Literals"), the fewer the
            nearer: 2002 has "Reserved words" below "COBOL words" and as a clause of its own;
  TEXT      the paths differ in words, a level renamed or the clause moved, and at least half of the lines the shorter of
            the two prints, its subclauses' included, are the lines of the other.

They are the same clause when each is the other's ONE best candidate. Two candidates at the best rank are AMBIGUOUS, and a
candidate no rank admits is another clause: both are refused by name (`refusal`), and decided by reading.

    Its cases: scripts/selftests/spec/clause_identity/test_clause_identity.py
"""
from __future__ import annotations

import collections
import dataclasses
import functools
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from cite import norm  # noqa: E402  (ONE notion of "the same words")

#: The titles a clause shares with every construct's: its subject is its own title under its parent's.
BLOCK_TITLES = ("general", "general format", "syntax rule", "general rule", "argument", "returned value", "rule")
#: What §2023:15 titles the two blocks the earlier editions title "Arguments" and "Returned values".
TITLED_ALSO = {"argument rule": "argument", "returned value rule": "returned value"}
PATH, LEVEL, TEXT, NONE = (3, 0), (2, 0), (1, 0), (0, 0)
#: A locator in running text: the editions number their clauses differently, so no line differs by one.
LOCATOR = re.compile(r"\b(?:[A-Z]|\d+)(?:\.\d+)+\b")
#: What an annex's heading prints before its title, a level of its own: 2023's heading prints nothing else.
ANNEX_STATUS = re.compile(r"^(\((?:normative|informative)\))\s*(.*)$")


def title_of(titles: dict[str, str], clause: str) -> str:
    """The title of `clause` in its one spelling (`extract_rule_catalog.canonical_title`)."""
    from extract_rule_catalog import canonical_title  # noqa: PLC0415
    title = canonical_title(titles.get(clause, "").replace("\\", ""))
    return TITLED_ALSO.get(title, title)


def subject(titles: dict[str, str], clause: str) -> tuple[str, ...]:
    """THE SUBJECT of a clause: its title, or, for a title every construct has ("Syntax rules", "Arguments"), its
    parent's subject with it."""
    title, parent = title_of(titles, clause), clause.rpartition(".")[0]
    if title not in BLOCK_TITLES or not parent:
        return (title,)
    return subject(titles, parent) + (() if is_parents_text(titles, clause) else (title,))


def is_parents_text(titles: dict[str, str], clause: str) -> bool:
    """Is `clause` a "General", the text of its parent and no level of its own? One with subclauses is a clause itself:
    §2023:12.4.5.5, the ACCESS MODE clause, is headed "General"."""
    return title_of(titles, clause) == "general" and not any(c.startswith(clause + ".") for c in titles)


def path(titles: dict[str, str], clause: str) -> tuple[str, ...]:
    """The titles from the division or annex down to `clause`."""
    parts = clause.split(".")
    levels = [".".join(parts[:n]) for n in range(1, len(parts) + 1)]
    own = [title_of(titles, c) for c in levels if not is_parents_text(titles, c)]
    if annex := ANNEX_STATUS.match(own[0]):
        own[:1] = annex.groups()
    return tuple(t for t in own if t)


def _within(short: tuple[str, ...], long: tuple[str, ...]) -> bool:
    """Is `short` the path `long` with levels left out?"""
    rest = iter(long)
    return all(t in rest for t in short)


@dataclasses.dataclass(frozen=True, eq=False)
class Clauses:
    """The clauses of one edition: its year, each clause's title, and the lines each prints below its own heading."""
    year: int
    titles: dict[str, str]
    text: dict[str, frozenset[str]]

    @functools.cached_property
    def by_subject(self) -> dict[tuple[str, ...], list[str]]:
        """The clauses that print text of their own, by subject: a heading over subclauses alone is no candidate."""
        out: dict[tuple[str, ...], list[str]] = collections.defaultdict(list)
        for clause in self.titles:
            if self.text.get(clause):
                out[subject(self.titles, clause)].append(clause)
        return out

    @functools.cache  # noqa: B019  (one object per held edition)
    def whole(self, clause: str) -> frozenset[str]:
        """The lines of `clause` and of every clause under it."""
        return frozenset().union(*(t for c, t in self.text.items() if c == clause or c.startswith(clause + ".")))


def clauses(year: int, lines: list[str]) -> Clauses:
    """The clauses of the ISO transcription `lines` of `year`, each read by the units' reading (`iso_body`)."""
    import citation  # noqa: PLC0415
    import extract_rule_catalog as erc  # noqa: PLC0415
    titles, text = {}, {}
    for clause, title, start, end in citation.iso_regions(lines):
        titles[clause] = title
        body = (norm(LOCATOR.sub("", t)) for _no, t, skip in erc.iso_body(erc.ISO[year], lines, start, end) if not skip)
        text[clause] = frozenset(t for t in body if t)
    return Clauses(year, titles, text)


@functools.cache
def held(year: int) -> Clauses:
    """The clauses of the held ISO edition `year`."""
    import spec_pdf  # noqa: PLC0415
    return clauses(year, spec_pdf.markdown(year).read_text(encoding="utf-8").splitlines())


def rank(a: Clauses, clause: str, b: Clauses, other: str) -> tuple[int, int]:
    """What two clauses of one subject share: PATH, LEVEL less the levels left out, TEXT, or NONE."""
    p, q = path(a.titles, clause), path(b.titles, other)
    if p == q:
        return PATH
    if _within(p, q) or _within(q, p):
        return LEVEL[0], -abs(len(p) - len(q))
    s, t = a.whole(clause), b.whole(other)
    return TEXT if s and t and 2 * len(s & t) >= min(len(s), len(t)) else NONE


def best(a: Clauses, clause: str, b: Clauses) -> list[str]:
    """The clauses of `b` that share most with `clause` of `a`: one, several (ambiguous), or none."""
    ranked = {o: r for o in b.by_subject.get(subject(a.titles, clause), []) if (r := rank(a, clause, b, o)) != NONE}
    top = max(ranked.values(), default=NONE)
    return [o for o, r in ranked.items() if r == top]


@functools.cache
def refusal(a: Clauses, clause: str, b: Clauses, other: str) -> str | None:
    """Why `other` of `b` is not `clause` of `a` in another edition, or None when it is."""
    here, there = f"§{a.year}:{clause}", f"§{b.year}:{other}"
    if subject(a.titles, clause) != subject(b.titles, other):
        return f"{there} is not {here}: another subject"
    for x, xc, y, yc, name in ((a, clause, b, other, here), (b, other, a, clause, there)):
        found = best(x, xc, y)
        if len(found) > 1 and yc in found:
            return f"{name} is ambiguous: " + " and ".join(f"§{y.year}:{c}" for c in found) + " share as much with it"
        if found != [yc]:
            return (f"{there} is not {here}: equal in title alone, "
                    + (f"{name} is " + " or ".join(f"§{y.year}:{c}" for c in found) if found
                       else "under another parent and with fewer than half its lines"))
    return None
