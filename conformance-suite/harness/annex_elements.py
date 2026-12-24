"""annex_elements.py — the elements each edition's text makes optional or processor-dependent, and what a test's `requires`
and a profile's claims may name of them (DESIGN-conformance-suite.md §3.1 `requires`, §5).

Each edition's own text lists its elements, under its own numbers:

    2002    Annex B.3, the processor-dependent elements                    `2002-B.3-<n>`
    2014    Annex A.3, the processor-dependent elements                    `2014-A.3-<n>`
            Annex A.4, the optional modules                                `2014-A.4.<n>`
    2023    Annex A.3 and Annex A.4                                        `A.3-<n>`, `A.4.<n>`

The 1985 text numbers no list, so it has no names here.

ONE ELEMENT, ONE NAME IN A HEADER. A test judged at 2023 names a 2023 element by its 2023 name, and that name stands for the
same element at each older edition whose text lists it. A test judged at no 2023 names the elements of its own editions
(`2014-A.3-6`). An element 2023 does not list (the PADDING CHARACTER clause, `2002-B.3-9`; ARITHMETIC IS STANDARD,
`2014-A.4.2`) has its own edition's name in every test.

`annex-elements.json` holds which 2023 element each older element is, null for one 2023 does not list. It has a key for
every element of an older list and for no other (`load`), and where docs/conformance/ states that an older row shares a
2023 row, the DOC AUDITS gate audit (scripts/docchecks/register.py) holds this file to it.

WHAT A PROFILE CLAIMS. A profile claims an element by its 2023 name, or by its own edition's name when 2023 does not list
it. `claim` answers what a profile must claim for a named element at one edition: the element's claim name where that
edition's text lists it, and None where it does not. An element an edition does not list is one every implementation of that
edition provides ("all standard language elements required by this International Standard and the optional or
processor-dependent language elements for which support is claimed", §2002:3.1.1), so a compiler has no choice to decline it
there: the RESUME statement is module A.4.12 at 2023 and a required element at 2002. At 85 a name holds as it is written.

Standard library only (config.py says why).
"""
from __future__ import annotations

import json
import re
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Iterable

NEWEST = "2023"
#: edition -> the lists its text gives, each `(the list's clause, what it numbers)`: an item list's element `n` is
#: `<clause>-<n>`, a module list's is `<clause>.<n>`.
ITEMS, MODULES = "items", "modules"
#: The clause of the module lists.
MODULE_LIST = "A.4"
LISTS: dict[str, tuple[tuple[str, str], ...]] = {
    "2002": (("B.3", ITEMS),),
    "2014": (("A.3", ITEMS), (MODULE_LIST, MODULES)),
    NEWEST: (("A.3", ITEMS), (MODULE_LIST, MODULES)),
}
OLDER = tuple(e for e in LISTS if e != NEWEST)
#: `<edition>-<element>` of an older edition, or the bare 2023 element.
NAME = re.compile(r"^(?:(?P<edition>" + "|".join(OLDER) + r")-)?(?P<element>(?P<list>[AB]\.[34])[-.](?P<number>[0-9]+))$")
FILE = "annex-elements.json"
#: The heading of a transcription's page, which can stand inside a list.
_PAGE = re.compile(r"Page [0-9]+\s*$")


def split(name: str) -> tuple[str, str] | None:
    """`(edition, element)` of an annex name, `A.3-12` being 2023's; None for a name of another form (a construct row's id)."""
    m = NAME.match(name)
    return (m.group("edition") or NEWEST, m.group("element")) if m else None


def edition_of(name: str) -> str | None:
    """The edition whose list an annex name is of, None for a name of another form."""
    parts = split(name)
    return parts[0] if parts else None


def qualified(edition: str, element: str) -> str:
    return element if edition == NEWEST else f"{edition}-{element}"


def order(name: str) -> tuple[int, str, str, int, str]:
    """A header's order: the 2023 names, then each older edition's, each by list and number, then the construct rows."""
    m = NAME.match(name)
    if m is None:
        return (2, "", "", 0, name)
    return (0 if m.group("edition") is None else 1, m.group("edition") or "", m.group("list"), int(m.group("number")), "")


def elements_of(text: str, edition: str) -> frozenset[str]:
    """The elements an edition's text lists: `<clause>-<n>` for each numbered item of an item list and `<clause>.<n>` for each
    subclause of a module list. 2023's A.4.1 is that list's General, no module."""
    names: set[str] = set()
    for clause, kind in LISTS[edition]:
        mark = re.escape(clause)
        if kind == MODULES:
            names |= {f"{clause}.{n}" for n, title in re.findall(rf"(?m)^#+ {mark}\.([0-9]+) (.*)$", text)
                      if title.strip() != "General"}
        elif head := re.search(rf"(?m)^#+ {mark} .*$", text):
            names |= {f"{clause}-{n}" for n in re.findall(r"(?m)^([0-9]+)\\\) ", _body(text, head.end()))}
    return frozenset(names)


def _body(text: str, start: int) -> str:
    """The text from `start` to the next heading that is no page's."""
    for heading in re.compile(r"(?m)^#+ (.*)$").finditer(text, start):
        if not _PAGE.match(heading.group(1)):
            return text[start:heading.start()]
    return text[start:]


@dataclass(frozen=True)
class Elements:
    """The elements of every edition's lists, and which 2023 element each older one is."""

    newest: frozenset[str] = frozenset()
    #: older edition -> its element -> the 2023 element it is, None for one 2023 does not list.
    older: dict[str, dict[str, str | None]] = field(default_factory=dict)

    @property
    def names(self) -> frozenset[str]:
        """Every name a test's `requires` may hold."""
        return self.newest | {qualified(e, x) for e, held in self.older.items() for x in held}

    @property
    def claimable(self) -> frozenset[str]:
        """Every name a profile may claim: a 2023 element, and an older one 2023 does not list."""
        return self.newest | {qualified(e, x) for e, held in self.older.items() for x, same in held.items() if same is None}

    def at(self, name: str, edition: str) -> tuple[str, ...]:
        """The elements of an older `edition` that are the 2023 element `name`, in the list's order."""
        return tuple(sorted((qualified(edition, x) for x, same in self.older.get(edition, {}).items() if same == name), key=order))

    def claim(self, name: str, edition: str) -> str | None:
        """What a profile must claim for `name` at `edition`, None when that edition's text does not list the element."""
        parts = split(name)
        if parts is None:
            return name                                     # a construct row: `optionalIn` says where it is optional
        of, element = parts
        if of != NEWEST:
            return (self.older[of][element] or name) if of == edition else None
        return None if edition in self.older and not self.at(name, edition) else name

    def claims(self, names: Iterable[str], edition: str) -> list[str]:
        """What a profile must claim for a test that names `names` to be judged at `edition`, each once, in order."""
        return sorted({c for n in names if (c := self.claim(n, edition)) is not None}, key=order)

    def problem(self, name: str, judged: Iterable[str]) -> str | None:
        """Why a test judged at `judged` (accepted or flagged there; empty for a program no edition's suite judges) may not name
        the known annex element `name`, or None."""
        judged, parts = list(judged), split(name)
        if parts is None or not judged:
            return None
        of, element = parts
        if of == NEWEST:
            if NEWEST in judged:
                return None
            own = [n for e in judged for n in self.at(name, e)]
            return (f"requires names {name!r}, a 2023 element, but the test is not judged at 2023: it names the elements of its "
                    f"own editions' lists ({', '.join(own) if own else 'none lists this one, so the element is required there'})")
        if of not in judged:
            return f"requires names {name!r}, an element of {of}'s list, but the test is not judged at {of}"
        if NEWEST in judged and (same := self.older[of][element]) is not None:
            return f"requires names {name!r}, which is the 2023 element {same!r}: a test judged at 2023 names it so"
        return None


def load(path: Path, texts: dict[str, str]) -> tuple[Elements, list[str]]:
    """The elements read from each edition's text (`texts`: edition -> its transcription) and `annex-elements.json` at `path`,
    and what is wrong with them: a list no element was read from, an element with no entry, an entry no text lists, a value
    that is no 2023 element."""
    lists = {e: elements_of(texts.get(e, ""), e) for e in LISTS}
    problems = [f"no element of {clause} was read from the {e} text" for e in LISTS for clause, _ in LISTS[e]
                if not any(x.startswith(clause) for x in lists[e])]
    raw: Any = json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {}
    older: dict[str, dict[str, str | None]] = {}
    for e in OLDER:
        held = raw.get(e, {})
        problems += [f"{e}: {x} has no entry (the 2023 element it is, or null)" for x in sorted(lists[e] - set(held))]
        problems += [f"{e}: {x} is no element the {e} text lists" for x in sorted(set(held) - lists[e])]
        problems += [f"{e}: {x} is {same!r}, no 2023 element" for x, same in held.items()
                     if same is not None and same not in lists[NEWEST]]
        older[e] = {x: same for x, same in held.items() if x in lists[e]}
    problems += [f"{e!r} is no older edition with a list" for e in raw if e not in OLDER and e != "$comment"]
    return Elements(lists[NEWEST], older), problems
