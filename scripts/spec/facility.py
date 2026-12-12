#!/usr/bin/env python3
"""The one facility resolver (DESIGN-conformance-suite.md section 3.5).

    python scripts/spec/facility.py --window function:ASIN       # the editions a facility exists at
    python scripts/spec/facility.py --check                       # every stored facility resolves and every band lies in its window

A row of the 2023 inventory whose band starts after 85 names the FACILITY that arrived with it: `construct:<id>` (a row of
`tests/version-matrix/constructs/`), `function:<NAME>` (`intrinsic-introductions.json`) or `word:<WORD>` (`reserved-words.json`).
This module is the only code that turns such a name into the editions it exists at (`Registry.window`); no window is copied
onto a row, so moving a window re-dates every row it bounds, and `band <= window` (`problems`) is the drift test. A window
is the SET of editions, not a start and an end: a reserved word can be reserved, released and reserved again.
The proposal of a row's facility is `facility_seed.py`'s; the conformance suite's harness reads only this module.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import re
import sys
from dataclasses import dataclass
from typing import Any, Iterable, Mapping

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import construct_store  # noqa: E402  (the construct catalogue's one reader)

VERSION_MATRIX = REPO / "tests" / "version-matrix"
INTRINSICS = VERSION_MATRIX / "intrinsic-introductions.json"
RESERVED_WORDS = VERSION_MATRIX / "reserved-words.json"

#: Each form of a facility name, with the shape of its name.
FORMS: dict[str, re.Pattern[str]] = {
    "construct": re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*"),
    "function": re.compile(r"[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)*"),
    "word": re.compile(r"[A-Z0-9]+(?:-[A-Z0-9]+)*"),
}


class FacilityError(ValueError):
    """A facility name that has no form, or names nothing the registers hold."""


@dataclass(frozen=True)
class Window:
    """The editions a facility exists at (ascending spellings) and the year it was introduced (its `introducedIn`, which an
    empty window keeps: a construct introduced and removed at one edition exists at none)."""

    editions: tuple[str, ...]
    introduced: int


def parse(text: str) -> tuple[str, str]:
    """`(form, name)` of a facility name; FacilityError for a text that is none of the three forms."""
    form, sep, name = text.partition(":")
    if not sep or form not in FORMS or not FORMS[form].fullmatch(name):
        raise FacilityError(f"{text!r} is not a facility name: {', '.join(f'{k}:<{k} name>' for k in FORMS)}")
    return form, name


class Registry:
    """Every facility the three registers hold, each with its window."""

    def __init__(self, windows: Mapping[str, Window]) -> None:
        self._windows = dict(windows)

    def __contains__(self, facility: str) -> bool:
        return facility in self._windows

    def names(self, form: str) -> list[str]:
        """The names of the facilities of `form`, in order."""
        return sorted(f.partition(":")[2] for f in self._windows if f.startswith(form + ":"))

    def window(self, facility: str) -> Window:
        """The window of `facility`; FacilityError when its form is wrong or no register holds it."""
        parse(facility)
        try:
            return self._windows[facility]
        except KeyError:
            raise FacilityError(f"{facility}: no register holds it ({_REGISTERS[facility.partition(':')[0]]})") from None

    @classmethod
    def from_repository(cls, editions: Iterable[str], root: pathlib.Path = REPO) -> "Registry":
        """The registers at `root`; `editions` are the spellings of the schema's editions, oldest first (`85`, `2002`, ...)."""
        spelled = list(editions)
        windows: dict[str, Window] = {}
        for c in construct_store.read_rows(root):
            start = int(c["introducedIn"])
            end = int(c["removedIn"]) if c.get("removedIn") else None
            windows[f"construct:{c['id']}"] = Window(
                tuple(e for e in spelled if int(e) >= start and (end is None or int(e) < end)), start)
        intrinsics = json.loads((root / INTRINSICS.relative_to(REPO)).read_text(encoding="utf-8"))
        for block in intrinsics["editions"]:
            start = int(block["edition"])
            for name in block["functions"]:
                windows[f"function:{name}"] = Window(tuple(e for e in spelled if int(e) >= start), start)
        words = json.loads((root / RESERVED_WORDS.relative_to(REPO)).read_text(encoding="utf-8"))["words"]
        for w in words:
            reserved = tuple(e for e in spelled if w.get(f"r{e}") is True)
            if reserved:
                windows[f"word:{w['word']}"] = Window(reserved, int(reserved[0]))
        return cls(windows)


_REGISTERS = {"construct": "tests/version-matrix/constructs/", "function": "tests/version-matrix/intrinsic-introductions.json",
              "word": "tests/version-matrix/reserved-words.json"}


def contained(band: Iterable[str], window: Window) -> list[str]:
    """The editions of `band` the window lacks: empty when `band <= window`."""
    return [e for e in band if e not in window.editions]


def starts_after(band: list[str], first: str) -> bool:
    """Does the band begin after the oldest edition, `first`?"""
    return bool(band) and band[0] != first


def problems(rows: Mapping[str, Mapping[str, Any]], registry: Registry, split) -> list[str]:
    """Each stored facility that names nothing or whose row exists at an edition its window lacks. `rows` is rule id to the
    store record (`editions`, `facility`); `split` reads a row's `editions` field into its band."""
    out: list[str] = []
    for rid, row in rows.items():
        if not (name := row.get("facility")):
            continue
        try:
            window = registry.window(name)
        except FacilityError as e:
            out.append(f"{rid}: {e}")
            continue
        if missing := contained(split(row.get("editions", "")), window):
            out.append(f"{rid}: exists at {','.join(missing)}, where {name} does not (its window is "
                       f"{','.join(window.editions) or 'no edition'}): the row's band or the facility's window is wrong")
    return out


def later_start(row: Mapping[str, Any], registry: Registry, split) -> bool:
    """Does the row's band begin after its facility's window does? Such a row records its own edge (section 3.5, S11)."""
    name = row.get("facility")
    if not name or name not in registry:
        return False
    band, window = split(row.get("editions", "")), registry.window(name).editions
    return bool(band and window) and band[0] != window[0]


def main(argv: list[str]) -> int:
    import inventory_schema  # noqa: PLC0415  (the CLI alone needs the inventory)
    from inventory_store import inventory_dir, read_store  # noqa: PLC0415

    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--window", metavar="FACILITY", help="print the editions a facility exists at")
    ap.add_argument("--check", action="store_true", help="every stored facility resolves and every band is inside its window")
    args = ap.parse_args(argv)
    schema = inventory_schema.load_schema()
    registry = Registry.from_repository(schema.editions)
    if args.window:
        w = registry.window(args.window)
        print(f"{args.window}: introduced {w.introduced}, exists at {','.join(w.editions) or 'no edition'}")
        return 0
    if args.check:
        store = read_store(inventory_dir(inventory_schema.NEWEST))
        split = lambda value: schema.split(value, schema.editions_sep)  # noqa: E731
        found = problems(store, registry, split)
        for p in found:
            print(f"  {p}")
        owed = sum(1 for row in store.values() if starts_after(split(row.get("editions", "")), schema.editions[0])
                   and not row.get("facility"))
        print(f"=== FACILITY: {'RED' if found else 'GREEN'} ({sum(1 for r in store.values() if r.get('facility'))} stored, "
              f"{len(found)} wrong, {owed} rows starting after {schema.editions[0]} owe one) ===")
        return 1 if found else 0
    ap.print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
