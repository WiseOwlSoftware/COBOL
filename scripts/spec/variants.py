#!/usr/bin/env python3
"""The content variants between two adjacent editions (DESIGN-conformance-suite.md section 3.5 "A rule whose content changed
says so", slice S12): the rules whose content differs on the two sides of an edition edge, each with the text of each edition.

    python scripts/spec/audit_variants.py --check        # the register is well formed, every citation checks, every seed item is accounted
    python scripts/spec/audit_variants.py --index        # the older rules that carry a variant, by change

A band models existence only. A rule of the older edition that exists at the newer one in other words (a restriction lifted, a
restriction added, an effect changed) is a VARIANT of the edge: a test of it placed on both sides needs a per-edition expected output (a
change that `alters` the effect) or is a flagged twin (a change that `restricts` what is legal); a change that `relaxes` it
leaves a test of the older form standing on both sides and asks a twin of the newly legal form; a facility the newer text no
longer describes (`removed`) places a test of it at the older edition only. The register of an
edge is one file, `tests/version-matrix/variants/<older>-<newer>.json`: one ITEM per entry of each change list the held newer text
prints (the annexes of its substantive changes, the options of its flag directive) and of docs/VERSION_CHANGE_REFERENCE.md Table 7,
each either a variant (the older rows it changes, the newer rows when it has them, a quotation of each edition) or a not-variant
with its class. An
independent refuter attacks every item once; its verdicts are `<older>-<newer>-refutations.jsonl` beside the register.

The schema (`inventory-schema.json` `variants`) owns the vocabulary: the changes and the expression each one needs of a test, the
classes of a not-variant, the seeds and the evidence rule. `Register.by_rule` is the one reader of the rules' variants; the
conformance suite's placement (`conformance-suite/harness/placement.py`) asks it; the audit of a register is `audit_variants.py`.
"""
from __future__ import annotations

import json
import pathlib
import sys
from dataclasses import dataclass
from functools import cached_property
from typing import Any, Iterable, Mapping

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
import inventory_schema  # noqa: E402  (the schema: the vocabulary of a variant)



@dataclass(frozen=True)
class Item:
    """One entry of a register: a variant or a not-variant."""

    id: str
    sources: tuple[str, ...]
    verdict: str
    title: str
    change: str | None
    klass: str | None
    rows_older: tuple[str, ...]
    rows_newer: tuple[str, ...]
    rows_latest: tuple[str, ...]
    ev_older: tuple[tuple[str, str | None], ...]
    ev_newer: tuple[tuple[str, str | None], ...]
    why: str


@dataclass(frozen=True)
class Register:
    edge: str
    older: str
    newer: str
    items: tuple[Item, ...]
    flag: Mapping[str, str]

    def variants(self) -> tuple[Item, ...]:
        return tuple(i for i in self.items if i.verdict == "variant")

    def by_rule(self) -> dict[str, tuple[Item, ...]]:
        """Each rule id to the variants that name it (`rows-older`, and `rows-latest` for a rule of the newest text no older
        rule carries into), in the register's order. Built once: the callers read it and do not change it."""
        return self._by_rule

    @cached_property
    def _by_rule(self) -> dict[str, tuple[Item, ...]]:
        out: dict[str, list[Item]] = {}
        for item in self.variants():
            for rule in (*item.rows_older, *item.rows_latest):
                out.setdefault(rule, []).append(item)
        return {rule: tuple(items) for rule, items in out.items()}

    def cleared(self) -> frozenset[str]:
        """The rules a not-variant item judges unchanged across the edge (the `RULE-` items name the rules they judge)."""
        return frozenset(rule for item in self.items if item.verdict == "not-variant" for rule in (*item.rows_older, *item.rows_latest))


EMPTY = Register("", "", "", (), {})


def _pair(raw: Iterable[Any]) -> tuple[str, str | None]:
    cite, quote = raw
    return str(cite), None if quote is None else str(quote)


def parse(doc: Mapping[str, Any]) -> Register:
    """The register a file holds; a malformed entry is a KeyError or TypeError naming nothing, so `problems` reads the raw document first."""
    edge = str(doc["edge"])
    older, _, newer = edge.partition("|")
    items = tuple(Item(
        id=e["id"], sources=tuple(e["sources"]), verdict=e["verdict"], title=e.get("title", ""), change=e.get("change"),
        klass=e.get("class"), rows_older=tuple(e.get("rows-older", ())), rows_newer=tuple(e.get("rows-newer", ())),
        rows_latest=tuple(e.get("rows-latest", ())),
        ev_older=tuple(_pair(p) for p in e.get("quotes-older", ())), ev_newer=tuple(_pair(p) for p in e.get("quotes-newer", ())),
        why=e.get("why", "")) for e in doc["items"])
    return Register(edge, older, newer, items, dict(doc.get(flag_key(edge), {})))


def flag_key(edge: str) -> str:
    """The register's key for the options of the newer text's flag directive: `flag-85` of 85|2002, `flag-02` of 2002|2014."""
    return f"flag-{edge.partition('|')[0][-2:]}"


def register_path(schema: inventory_schema.Schema, edge: str) -> pathlib.Path:
    return REPO / schema.variants["edges"][edge]["register"]


def load(edge: str = "85|2002", schema: inventory_schema.Schema | None = None) -> Register:
    """The register of `edge`."""
    schema = schema or inventory_schema.load_schema()
    return parse(json.loads(register_path(schema, edge).read_text(encoding="utf-8")))
