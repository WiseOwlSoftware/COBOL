#!/usr/bin/env python3
"""one_leg_families.py -- THE TEST FAMILIES CI RUNS ON ONE OS LEG (kb/Work PB6591 decision, PB6592).

The merge group's whole-population shards run every test class on both legs except the families
`tests/_shared/one-leg-families.json` declares: each names an assembly key, the STEM of its partition classes (so
`...BothRunnersVerdictDriftTests_P0` to `_P31`, and a partition added later, match with no edit) and the one leg that runs
it. This module is the Python reader of that ONE declaration; the C# reader is `tests/_shared/Gate/OneLegFamilies.cs`
(the dealer: a class of a family declared for the other leg is dealt to no shard). Its two Python callers:

  scripts/test_population.py check   the population check expects the family on its leg only: on the other leg a case that
                                     ran is RAN ON THE WRONG LEG (red) and a case that did not is not NEVER RAN;
  scripts/shard_weights.py           `generate` weighs the family on its own leg's observations only.

A malformed declaration is a `DeclarationError`, never an empty list: a family silently unexempted would run on both legs.
`python scripts/one_leg_families.py --self-test` runs the reader's self-test.
"""
from __future__ import annotations

import json
import re
import sys
import tempfile
from pathlib import Path
from typing import NamedTuple

from standard_streams import ensure_utf8

REPO = Path(__file__).resolve().parent.parent
DECLARATION = "tests/_shared/one-leg-families.json"
#: The schema `tests/_shared/Gate/OneLegFamilies.cs` `OneLegFamilies.Schema` reads exactly this one.
SCHEMA = 1
#: The legs a family may name: CI's `runner.os`, which also spells the shard artifacts (`test-results-<OS>-shard-<k>`).
LEGS = ("Linux", "Windows")


class DeclarationError(ValueError):
    """The declaration cannot be read: the check or the weights that needed it cannot run (never a silent default)."""


class Family(NamedTuple):
    assembly: str   #: the test assembly's key (`WiseOwl.Cobol.Tests.<key>`)
    stem: str       #: the full class name up to the partition index
    leg: str        #: the one leg that runs the family


def parse(text: str, source: str = DECLARATION) -> list[Family]:
    """The families `text` declares. Raises DeclarationError naming the defect (a mirror of OneLegFamilies.Parse)."""
    try:
        doc = json.loads(text)
    except json.JSONDecodeError as error:
        raise DeclarationError(f"{source} is not JSON ({error})") from error
    if not isinstance(doc, dict) or doc.get("schema") != SCHEMA or isinstance(doc.get("schema"), bool):
        raise DeclarationError(f"{source} is not schema {SCHEMA}")
    entries = doc.get("families")
    if not isinstance(entries, list):
        raise DeclarationError(f"{source} carries no families array")
    families: list[Family] = []
    for entry in entries:
        if not isinstance(entry, dict):
            raise DeclarationError(f"{source}: a family is not an object")
        fields = {}
        for name in ("assembly", "stem", "leg"):
            value = entry.get(name)
            if not isinstance(value, str) or not value.strip():
                raise DeclarationError(f"{source}: a family has no '{name}' text")
            fields[name] = value
        if fields["leg"] not in LEGS:
            raise DeclarationError(f"{source}: the family '{fields['stem']}' names the leg '{fields['leg']}', "
                                   f"not one of {' or '.join(LEGS)}")
        family = Family(**fields)
        if any(f.assembly == family.assembly and f.stem == family.stem for f in families):
            raise DeclarationError(f"{source}: the family '{family.stem}' of {family.assembly} is declared twice")
        families.append(family)
    return families


def read(repo: Path = REPO) -> list[Family]:
    """The repository's declaration; an unreadable file is a DeclarationError too."""
    path = repo / DECLARATION
    try:
        return parse(path.read_text(encoding="utf-8"), DECLARATION)
    except OSError as error:
        raise DeclarationError(f"{DECLARATION} cannot be read: {error}") from error


def partition_pattern(stem: str) -> re.Pattern[str]:
    """A class of the family: the stem and the digits of its partition index, and nothing more (the C# `IsPartitionOf`)."""
    return re.compile(re.escape(stem) + r"[0-9]+\Z")


def is_partition_of(class_name: str, stem: str) -> bool:
    return partition_pattern(stem).match(class_name) is not None


def off_leg(families: list[Family], assembly: str, class_name: str, leg: str) -> bool:
    """Is `class_name` of `assembly` a class of a family declared for a leg other than `leg`?"""
    return any(f.leg != leg and f.assembly == assembly and is_partition_of(class_name, f.stem) for f in families)


# -- the self-test -----------------------------------------------------------------------------------------------------

def self_test() -> int:
    failures: list[str] = []

    def expect(arm: str, ok: bool) -> None:
        if not ok:
            failures.append(arm)

    good = json.dumps({"schema": 1, "families": [{"assembly": "Conformance", "stem": "N.Fam_P", "leg": "Linux"}]})
    families = parse(good)
    expect("one family read", families == [Family("Conformance", "N.Fam_P", "Linux")])
    # stem matching: the index digits and nothing more; a partition added later matches with no edit
    expect("partition 0 matches", is_partition_of("N.Fam_P0", "N.Fam_P"))
    expect("partition 31 matches", is_partition_of("N.Fam_P31", "N.Fam_P"))
    expect("a partition 99 added later matches", is_partition_of("N.Fam_P99", "N.Fam_P"))
    expect("the bare stem is no partition", not is_partition_of("N.Fam_P", "N.Fam_P"))
    expect("a longer name is no partition", not is_partition_of("N.Fam_P1Extra", "N.Fam_P"))
    expect("another namespace is no partition", not is_partition_of("M.N.Fam_P1", "N.Fam_P"))
    expect("a prefix class is no partition", not is_partition_of("N.Fam_Px1", "N.Fam_P"))
    # off-leg: the family's own leg runs it, the other leg does not, and another assembly's class of the name is none
    expect("off the Windows leg", off_leg(families, "Conformance", "N.Fam_P3", "Windows"))
    expect("on the Linux leg", not off_leg(families, "Conformance", "N.Fam_P3", "Linux"))
    expect("another assembly is never off-leg", not off_leg(families, "Unit", "N.Fam_P3", "Windows"))
    expect("another class is never off-leg", not off_leg(families, "Conformance", "N.Other", "Windows"))
    # every malformed declaration is refused with the defect named
    for arm, text, says in (
            ("not JSON", "not json", "not JSON"),
            ("schema 2", '{"schema": 2, "families": []}', "not schema 1"),
            ("schema true", '{"schema": true, "families": []}', "not schema 1"),
            ("no families", '{"schema": 1}', "no families array"),
            ("a family not an object", '{"schema": 1, "families": [1]}', "not an object"),
            ("no stem", '{"schema": 1, "families": [{"assembly": "A", "leg": "Linux"}]}', "'stem'"),
            ("an empty assembly", '{"schema": 1, "families": [{"assembly": " ", "stem": "S", "leg": "Linux"}]}', "'assembly'"),
            ("an unknown leg", '{"schema": 1, "families": [{"assembly": "A", "stem": "S", "leg": "macOS"}]}', "'macOS'"),
            ("a duplicate", '{"schema": 1, "families": [{"assembly": "A", "stem": "S", "leg": "Linux"},'
                            ' {"assembly": "A", "stem": "S", "leg": "Windows"}]}', "declared twice")):
        try:
            parse(text)
            failures.append(f"{arm}: accepted")
        except DeclarationError as error:
            expect(f"{arm}: names the defect", says in str(error))
    expect("an empty list is a valid declaration of nothing", parse('{"schema": 1, "families": []}') == [])
    with tempfile.TemporaryDirectory(prefix="one-leg-families-") as scratch:
        try:
            read(Path(scratch))
            failures.append("a missing file: accepted")
        except DeclarationError as error:
            expect("a missing file is named", DECLARATION in str(error))
    committed = read()
    expect("the committed declaration names the runner-drift family on Linux",
           Family("Conformance", "WiseOwl.Cobol.Tests.Conformance.BothRunnersVerdictDriftTests_P", "Linux") in committed)
    for failure in failures:
        print(f"  FAIL  {failure}")
    print(f"=== ONE-LEG FAMILIES SELF-TEST: {'GREEN' if not failures else f'{len(failures)} FAILURE(S)'} ===")
    return 0 if not failures else 1


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(self_test())
    print(__doc__)
    sys.exit(2)
