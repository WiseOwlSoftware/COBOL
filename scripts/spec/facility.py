#!/usr/bin/env python3
"""The one facility resolver (DESIGN-conformance-suite.md section 3.5, kb/Work PB4689).

    python scripts/spec/facility.py --window function:ASIN       # the editions a facility exists at
    python scripts/spec/facility.py --review                      # the rows no seed step answers, by clause
    python scripts/spec/facility.py --check                       # every stored facility resolves and every band lies in its window

A row of the 2023 inventory whose band starts after 85 names the FACILITY that arrived with it: `construct:<id>` (a row of
`tests/version-matrix/constructs/`), `function:<NAME>` (`intrinsic-introductions.json`) or `word:<WORD>` (`reserved-words.json`).
This module is the only code that turns such a name into the editions it exists at (`Registry.window`); no window is copied
onto a row, so moving a window re-dates every row it bounds, and `band <= window` (`problems`) is the drift test. A window
is the SET of editions, not a start and an end: a reserved word can be reserved, released and reserved again.

The seed (`seed`) proposes a row's facility in this order, and the first that answers wins:

  decision   `tests/version-matrix/facility-decisions.json`: the reviewers' word, keyed by rule id or by a clause number
             (the longest key that is the rule's section or a clause above it), each with its `why`; `none` says the
             rule names no facility (a band wider than the facility's window is then a finding to be settled, not a gap);
  function   a clause 15 rule whose subject is `<NAME> function`, for a name the intrinsic table lists;
  construct  a rule whose subject (`ALIGNED clause`) is the name of exactly one construct (`aligned-clause-2002`).

A row no step answers that starts after the oldest edition OWES a facility (`--review` lists them; S11 gives such a row its own
edge). A seed whose band is not inside its window is not proposed, it is a finding: the row exists at an edition its facility
does not, so one of the two is wrong (`Proposal`). The seed is a proposal, written
to the store through `row_fields.py --batch` and `record_verdicts.py`; `row_fields.py --check` holds the store to it.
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
#: The reviewers' word over the seed: `{"decisions": {"<rule-id or clause>": {"facility": "...", "why": "..."}}}`.
DECISIONS = VERSION_MATRIX / "facility-decisions.json"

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


def slug(text: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def construct_bases(registry: Registry) -> dict[str, list[str]]:
    """A construct's name without its edition suffix (`aligned-clause-2002`, `alter-removed-2002` -> `aligned-clause`,
    `alter`) to the construct names that carry it."""
    out: dict[str, list[str]] = {}
    for name in registry.names("construct"):
        out.setdefault(re.sub(r"-(?:removed-)?\d{4}$", "", name), []).append(name)
    return out


def decisions_of(path: pathlib.Path = DECISIONS) -> dict[str, dict[str, str]]:
    """The reviewers' decisions, key to `{"facility": ..., "why": ...}`; a key that is neither a rule id nor a clause
    number, a facility name of no form, or an entry without its `why` is refused."""
    raw = json.loads(path.read_text(encoding="utf-8")).get("decisions", {}) if path.is_file() else {}
    for key, entry in raw.items():
        if not (re.fullmatch(r"(?:\d+|[A-Z])(?:\.\d+)*", key) or re.fullmatch(r"[A-Z]+-[A-Za-z0-9.]+(?:-\d+)?", key)):
            raise ValueError(f"{path.name}: {key!r} is neither a clause number nor a rule id")
        if not entry.get("why") or set(entry) != {"facility", "why"}:
            raise ValueError(f"{path.name}: {key}: an entry is its `facility` and its `why`")
        if entry["facility"] != NONE:
            parse(entry["facility"])
    return raw


def decided(rule: Mapping[str, Any], decisions: Mapping[str, Mapping[str, str]]) -> str | None:
    """The facility a decision gives `rule`: its own id's, else the nearest clause above (or at) its section."""
    if rule["id"] in decisions:
        return decisions[rule["id"]]["facility"]
    parts = rule["section"].split(".")
    for n in range(len(parts), 0, -1):
        if (key := ".".join(parts[:n])) in decisions:
            return decisions[key]["facility"]
    return None


@dataclass(frozen=True)
class Proposal:
    """What the seed says of one row: its `facility` (None when no step answers or the band is not inside the window), and a
    `finding` when a step answered with a facility whose window lacks an edition of the row's band. A finding is `firm` when
    a decision or the clause 15 step gave the facility: that is a wrong decision or a wrong band, and the audit is red on it.
    A construct named by the row's subject alone is a guess, so its finding is only listed (`--review`)."""

    facility: str | None
    finding: str | None = None
    firm: bool = False


#: A decision that says a rule names no facility, whatever its clause's decision or its subject says.
NONE = "none"


class Seeder:
    """The proposal of a row's facility: the steps of the module's docstring, over one registry and one decisions file."""

    def __init__(self, registry: Registry, decisions: Mapping[str, Mapping[str, str]] | None = None) -> None:
        self.registry = registry
        self.decisions = decisions_of() if decisions is None else decisions
        self._bases = construct_bases(registry)

    def candidate(self, rule: Mapping[str, Any]) -> tuple[str | None, bool]:
        """`(facility, firm)` from the first step that answers `rule`, whatever its band: `firm` for a decision and the
        clause 15 step, not for a construct named by the subject alone. `(None, False)` when no step answers."""
        if (d := decided(rule, self.decisions)) is not None:
            return (None if d == NONE else d), True
        subject = rule.get("subject", "")
        if rule["section"].startswith("15.") and subject.endswith(" function"):
            name = subject[: -len(" function")].upper()
            if f"function:{name}" in self.registry:
                return f"function:{name}", True
        own = self._bases.get(slug(subject), [])
        return (f"construct:{own[0]}", False) if len(own) == 1 else (None, False)

    def propose(self, rule: Mapping[str, Any], band: list[str]) -> Proposal:
        """The proposal for a rule whose band is `band`."""
        name, firm = self.candidate(rule)
        if name is None:
            return Proposal(None)
        window = self.registry.window(name)
        if missing := contained(band, window):
            return Proposal(None, f"{rule['id']}: exists at {','.join(missing)}, where {name} does not (its window is "
                                  f"{','.join(window.editions) or 'no edition'}): the row's band or the facility's window "
                                  f"is wrong", firm)
        return Proposal(name)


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
    import inventory_schema  # noqa: PLC0415  (this module is read by it at load; the CLI needs it after)
    from inventory_store import inventory_dir, read_store  # noqa: PLC0415

    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--window", metavar="FACILITY", help="print the editions a facility exists at")
    ap.add_argument("--review", action="store_true", help="the rows no seed step answers, by clause and subject")
    ap.add_argument("--check", action="store_true", help="every stored facility resolves and every band is inside its window")
    args = ap.parse_args(argv)
    schema = inventory_schema.load_schema()
    registry = Registry.from_repository(schema.editions)
    if args.window:
        w = registry.window(args.window)
        print(f"{args.window}: introduced {w.introduced}, exists at {','.join(w.editions) or 'no edition'}")
        return 0
    store = read_store(inventory_dir(inventory_schema.NEWEST))
    split = lambda value: schema.split(value, schema.editions_sep)  # noqa: E731
    if args.check:
        found = problems(store, registry, split)
        for p in found:
            print(f"  {p}")
        owed = sum(1 for rid, row in store.items() if starts_after(split(row.get("editions", "")), schema.editions[0])
                   and not row.get("facility"))
        print(f"=== FACILITY: {'RED' if found else 'GREEN'} ({sum(1 for r in store.values() if r.get('facility'))} stored, "
              f"{len(found)} wrong, {owed} rows starting after {schema.editions[0]} owe one) ===")
        return 1 if found else 0
    if args.review:
        rules = inventory_schema.NEWEST.rules()
        seeder = Seeder(registry)
        owing: dict[tuple[str, str], list[str]] = {}
        findings: list[str] = []
        for rule in rules:
            band = split(store.get(rule["id"], {}).get("editions", ""))
            proposal = seeder.propose(rule, band)
            if proposal.finding:
                findings.append(("FIRM " if proposal.firm else "") + proposal.finding)
            if proposal.facility is None and starts_after(band, schema.editions[0]):
                owing.setdefault((rule["section"], rule["subject"]), []).append(rule["id"])
        for f in findings:
            print(f"FINDING {f}")
        for (section, subject), ids in sorted(owing.items(), key=lambda kv: [int(p) if p.isdigit() else 0 for p in kv[0][0].split(".")]):
            print(f"{section}\t{subject}\t{len(ids)}\t{store[ids[0]].get('editions', '')}")
        print(f"{sum(len(v) for v in owing.values())} rows owe a facility")
        return 0
    ap.print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
