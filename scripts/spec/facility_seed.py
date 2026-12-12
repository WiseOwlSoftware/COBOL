#!/usr/bin/env python3
"""The seed of a row's facility (DESIGN-conformance-suite.md section 3.5).

    python scripts/spec/facility_seed.py --review      # the rows no seed step answers, by clause, and the findings

The seed proposes a row's facility in this order, and the first that answers wins:

  decision   `tests/version-matrix/facility-decisions.json`: the reviewers' word, keyed by rule id or by a clause number
             (the longest key that is the rule's section or a clause above it), each with its `why`; `none` says the
             rule names no facility (a band wider than the facility's window is then a finding to be settled, not a gap);
  function   a clause 15 rule whose subject is `<NAME> function`, for a name the intrinsic table lists;
  construct  a rule whose subject (`ALIGNED clause`) is the name of exactly one construct (`aligned-clause-2002`).

A row no step answers that starts after the oldest edition OWES a facility (`--review` lists them; S11 gives such a row its own
edge). A proposal whose window lacks an edition of the row's band is not made, it is a finding: the row exists at an edition its
facility does not, so one of the two is wrong (`Proposal`). The seed is written to the store through `row_fields.py --batch` and
`record_verdicts.py`; `row_fields.py --check` holds the store to it. The windows are `facility.py`'s.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import re
import sys
from dataclasses import dataclass
from typing import Any, Mapping

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
from facility import Registry, contained, parse, starts_after  # noqa: E402

#: The reviewers' word over the seed: `{"decisions": {"<rule-id or clause>": {"facility": "...", "why": "..."}}}`.
DECISIONS = REPO / "tests" / "version-matrix" / "facility-decisions.json"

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


def main(argv: list[str]) -> int:
    import inventory_schema  # noqa: PLC0415  (the CLI alone needs the inventory)
    from inventory_store import inventory_dir, read_store  # noqa: PLC0415

    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--review", action="store_true", help="the rows no seed step answers, by clause and subject, and the findings")
    args = ap.parse_args(argv)
    if not args.review:
        ap.print_help()
        return 2
    schema = inventory_schema.load_schema()
    registry = Registry.from_repository(schema.editions)
    store = read_store(inventory_dir(inventory_schema.NEWEST))
    split = lambda value: schema.split(value, schema.editions_sep)  # noqa: E731
    seeder = Seeder(registry)
    owing: dict[tuple[str, str], list[str]] = {}
    findings: list[str] = []
    for rule in inventory_schema.NEWEST.rules():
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


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
