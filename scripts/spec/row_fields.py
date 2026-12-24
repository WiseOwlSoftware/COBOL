#!/usr/bin/env python3
"""The row fields of the 2023 inventory: `restricts`, `restricts-by`, `identified-as`, `enumerates`, `sets-exception`,
`sets-exception-by`, `facility`.

    python scripts/spec/row_fields.py --batch <out.json>   # the seed with the decisions over it, as a record_verdicts batch
    python scripts/spec/row_fields.py --check              # the store holds exactly that (a gate audit)
    python scripts/spec/row_fields.py --review             # the rows a reviewer reads: SR `no` or `other`, every AR row

DESIGN-conformance-suite.md section 6.1 decides the row fields once, because a row holds a `rule-digest` and not its text,
and `obligations.py` derives each row's obligations from them. The schema's `row-fields` object is their one rule
(`Schema.row_fields`, asked by the view: a rule of the kind without its field is refused). This module proposes them:

  restricts       SR, FMT  a lexical pass over the rule's text: `yes` where it carries a restricting form (RESTRICTING, in
                           order; the first that matches is the words cited in `restricts-by`), otherwise `no`. An FMT row
                           restricts by its notation (its words are `general format`).
  identified-as   SR, FMT  from the heading the rule stands under in the spec text: SR under `Syntax rules` is `syntax-rule`,
                           FMT under `General format(s)` is `general-format`, an FMT elsewhere `other`. An SR outside a Syntax
                           rules heading has no seed: DECISIONS decides each one (a new one is refused until it does).
  enumerates      DOC      `none`, or the values `conformance-suite/implementor-defined.json` lists for the item (section 3.3).
  sets-exception  AR       a lexical pass for a constraint a run-time value can violate (EXCEPTION, in order; the first that
                           matches is the words cited in `sets-exception-by`): evaluating the function with such a value sets
                           EC-ARGUMENT-FUNCTION (§2023:15.3), so the row owes a test observing it from 2002.
  facility        every    the facility a row that starts after the oldest edition exists for (facility_seed.py: its decisions
                  kind     file, the function a clause 15 rule is of, the construct a rule's subject names), held to its
                           window: a facility whose window lacks an edition of the row's band is not proposed.

The passes are SEEDS. DECISIONS (`tests/version-matrix/row-field-decisions.json`) is the reviewers' word over them, one
entry per rule with its `why`: the independent refuter's corrections and the decided SR rows outside a
Syntax rules heading. A row a pass gets wrong is corrected there, never by loosening a pattern around one row.
"""
from __future__ import annotations

import argparse
import functools
import json
import pathlib
import re
import sys
from typing import Callable

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import citation  # noqa: E402  (the clauses of a transcription and their headings)
import facility  # noqa: E402  (the one resolver of a facility's window)
import facility_seed  # noqa: E402  (the proposal of a row's facility)
import inventory_schema  # noqa: E402
import spec_headings  # noqa: E402  (the one general-format heading pattern)
from inventory_store import inventory_dir, read_store  # noqa: E402  (the store; the view refuses a row it disagrees with)

IMPLEMENTOR_DEFINED = REPO / "conformance-suite" / "implementor-defined.json"
#: The reviewers' word over the seed: `{"decisions": {"<rule-id>": {"<field>": "<value>", ..., "why": "<reason>"}}}`.
DECISIONS = REPO / "tests" / "version-matrix" / "row-field-decisions.json"
VERDICT = "=== ROW FIELDS: "

#: The forms that restrict, in order; the first that matches in a rule's text is cited. A rule that carries none `restricts: no`.
RESTRICTING: tuple[re.Pattern[str], ...] = tuple(re.compile(p, re.IGNORECASE) for p in (
    r"\bshall not\b",
    r"\bshall\b",
    r"\b(?:may|can) (?:be |only be )?\w+(?: \w+){0,6} only\b",       # may be specified only; may be omitted only
    r"\bmay not\b|\bcannot\b|\bcan not\b|\bmust(?: not)?\b",
    r"\bonly\b(?: \w+){0,4} may\b",                                  # only the NATIONAL phrase may be specified
    r"\bis (?:not )?(?:required|permitted|allowed|prohibited|restricted)\b|\bare (?:not )?(?:required|permitted|allowed|prohibited|restricted)\b",
    r"\bonly\b",
    r"\bexcept\b|\bwith the exception of\b|\bother than\b",          # a permission with its exception
    r"\b(?:neither|none of|no)\b[^.]{0,120}\bmay\b",                   # no entry ... may occur; none of them may be
    r"\bmutually exclusive\b|\bmaximum number of\b|\bpermissible\b",
    r"\bat (?:most|least) \w+\b|\bno more than\b|\bnot more than\b",
))


#: The constraints of an argument rule that a run-time value can violate, in order; the first that matches is cited. An
#: argument whose evaluation gives a value the function's rules do not permit sets EC-ARGUMENT-FUNCTION (§2023:15.3); a
#: rule of class, category, usage or kind of operand is checked at compile time and matches none.
EXCEPTION: tuple[re.Pattern[str], ...] = tuple(re.compile(p, re.IGNORECASE) for p in (
    r"\bEC-[A-Z]+(?:-[A-Z]+)* exception condition is set to exist\b",
    r"\bthe value of argument-\d+ shall\b[^.;]*\w",                   # to the end of its sentence: the bound is the words
    r"\bmagnitude of the value shall\b[^.;]*\w",
    r"\b(?:positive|nonnegative)(?: nonzero)? integer\b(?: (?:less|greater) than [\d,]+)?|\bzero or (?:a )?positive\b",
    r"\binteger (?:greater|less) than(?: or equal to)? (?:[\d,]+|zero)(?: and (?:greater|less) than [\d,]+)?",
    r"\bargument-\d+ shall have one of the following\b(?: \w+){0,2}|\bshall be used in argument-\d+\b",
    r"\b(?:in|a value in) (?:integer date|standard numeric time) form\b|\binteger of the form \w+",
    r"\b(?:content|contents) of argument-\d+ shall\b(?: \w+){0,4}|\bwhose content\b(?: \w+){0,3}",
    r"\bshall not exceed \d+\b|\bshall be less than \d+\b",
    r"\b(?:shall not be|nor [\w-]+ shall be) of zero length\b",
    r"\b(?:at least |exactly )?(?:one|\d+) character positions? in length\b|\b(?:single|one) character\b",
    r"\bat least one non-space character\b|\bshall be digits\b|\bshall be a valid\b(?: \w+){0,3}",
    r"\bvalues in the range\b(?: \w+){0,3}|\bthe sum of\b(?: \w+){0,8} shall be\b(?: \w+){0,3}",
))

#: The heading of the explicit syntax rules; the 2002 and 2014 texts print some as `Syntax Rules`.
SYNTAX_RULES = re.compile(r"Syntax rules?", re.IGNORECASE)
#: Each yes/no row field to the field that cites its words from the rule's text, present exactly when it is `yes` (the
#: schema's `present-when`; an FMT row's `general format` names its notation, not its text).
BY: dict[str, str] = {next(iter(rule["present-when"])): name
                      for name, rule in inventory_schema.load_schema().row_fields.items() if "present-when" in rule}


def restricting_words(text: str) -> str:
    """The words of the first restricting form `text` carries (lower-case, whitespace as one space), or ''."""
    for pattern in RESTRICTING:
        if m := pattern.search(text):
            return " ".join(m.group(0).lower().split())
    return ""


def exception_words(text: str) -> str:
    """The words of the first run-time value constraint `text` carries (lower-case, whitespace as one space), or ''."""
    flat = " ".join(text.split())
    for pattern in EXCEPTION:
        if m := pattern.search(flat):
            return " ".join(m.group(0).lower().split())
    return ""


@functools.cache
def headings(year: int = inventory_schema.NEWEST.year) -> dict[str, str]:
    """The locator of each clause to its heading, in the text of the edition `year`: a 1985 heading without the number and the
    markup it is printed with."""
    return {locator: re.sub(r"^\d[\d.]*\s+|[║*]|</?\w+>", "", title.lstrip("║*")).strip()
            for locator, title, *_ in citation.regions(year)[1]}


def identity(rule: dict, heads: dict[str, str]) -> str | None:
    """`identified-as` of an SR or FMT rule from the heading its section carries; None for an SR outside a Syntax rules
    heading, which only a decision places (65 of them: clauses 5 to 9, 14.7 and 14.8, the conformance rules of parameters)."""
    heading = heads.get(rule.get("locator", rule["section"]), "")   # a 1985 rule's `section` is the Roman numeral alone
    if rule["kind"] == "SR":
        return "syntax-rule" if SYNTAX_RULES.fullmatch(heading) else None
    return "general-format" if spec_headings.GENERAL_FORMAT_TITLE.fullmatch(heading) else "other"


def enumerated() -> dict[str, str]:
    """`DOC-A.1-<n>` to the values implementor-defined.json lists for the item."""
    items = json.loads(IMPLEMENTOR_DEFINED.read_text(encoding="utf-8")).get("items", {}) if IMPLEMENTOR_DEFINED.is_file() else {}
    return {e["row"]: ",".join(e["values"]) for e in items.values()}


def decisions_of(path: pathlib.Path = DECISIONS) -> dict[str, dict[str, str]]:
    """The reviewers' decisions, rule id to `{field: value}`; an entry that names no row field, a field that is none, or
    no `why` is refused."""
    raw = json.loads(path.read_text(encoding="utf-8")).get("decisions", {}) if path.is_file() else {}
    out: dict[str, dict[str, str]] = {}
    for rid, entry in raw.items():
        fields = {k: v for k, v in entry.items() if k != "why"}
        decidable = set(inventory_schema.ROW_FIELDS) - {"facility"}   # a facility is decided in facility-decisions.json
        if not entry.get("why") or not fields or set(fields) - decidable:
            raise ValueError(f"{path.name}: {rid}: a decision names row fields of {sorted(decidable)} and its `why`")
        out[rid] = fields
    return out


def seed(rules: list[dict], decisions: dict[str, dict[str, str]], heads: dict[str, str] | None = None,
         values: dict[str, str] | None = None, facilities: Callable[[dict], str | None] | None = None) -> list[dict[str, str]]:
    """One record per rule that has a row field: the lexical seed, then the reviewers' decisions over it. `heads` and
    `values` are the spec's headings and implementor-defined.json's enumerated values, read when not given;
    `facilities` answers a rule's facility (`facility_seed.Seeder.propose` over its band), None for a pass that proposes none.
    An SR outside a Syntax rules heading that no decision places is refused: there is no default for it."""
    heads = headings() if heads is None else heads
    values = enumerated() if values is None else values
    records = []
    for rule in rules:
        kind, rid = rule["kind"], rule["id"]
        decided = decisions.get(rid, {})
        if kind in ("SR", "FMT"):
            words = "general format" if kind == "FMT" else restricting_words(rule["text"])
            rec = {"restricts": "yes" if words else "no", "restricts-by": words, "identified-as": identity(rule, heads)}
            if rec["identified-as"] is None and "identified-as" not in decided:
                raise ValueError(f"{rid}: an SR outside a Syntax rules heading ({heads.get(rule['section'], '')!r}) needs "
                                 f"its identified-as decided in {DECISIONS.name}")
        elif kind == "DOC":
            rec = {"enumerates": values.get(rid, "none")}
        elif kind == "AR":
            words = exception_words(rule["text"])
            rec = {"sets-exception": "yes" if words else "no", "sets-exception-by": words}
        else:
            rec = {}
        if facilities is not None and (name := facilities(rule)):
            rec["facility"] = name
        if not rec:
            continue
        rec.update(decided)
        for flag, by in BY.items():
            if rec.get(flag) == "no":
                rec[by] = ""
        records.append({"rule-id": rid, **{k: v for k, v in rec.items() if v != ""}})
    return records


def drift(records: list[dict[str, str]], store: dict[str, dict], text: dict[str, str]) -> list[str]:
    """Each row whose stored row fields differ from its record of the seed with the decisions over it, each row that holds
    a facility its record does not, and each record that cites words its rule's `text` (rule id to text) does not carry."""
    seeded = {r["rule-id"] for r in records}
    out = [f"{rid}: the store holds facility {row['facility']}, which the seed and decisions do not give"
           for rid, row in store.items() if row.get("facility") and rid not in seeded]
    for rec in records:
        rid = rec["rule-id"]
        held = {f: store.get(rid, {}).get(f, "") for f in inventory_schema.ROW_FIELDS}
        want = {f: rec.get(f, "") for f in inventory_schema.ROW_FIELDS}
        if held != want:
            out.append(f"{rid}: the store holds / the seed and decisions give "
                       f"{ {f: (held[f], want[f]) for f in want if held[f] != want[f]} }")
        flat = " ".join(text[rid].split()).lower()
        out += [f"{rid}: {f} cites {rec[f]!r}, which the rule's text does not carry" for f in BY.values()
                if rec.get(f) and rec[f] != "general format" and rec[f] not in flat]
    return out


def catalog_rules() -> list[dict]:
    return inventory_schema.NEWEST.rules()


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--batch", type=pathlib.Path, help="write the seed and the decisions as a record_verdicts batch")
    ap.add_argument("--check", action="store_true", help="the store holds the seed with the decisions over it")
    ap.add_argument("--review", action="store_true", help="print each SR the pass calls `no` or places `other`, and every AR")
    args = ap.parse_args(argv)
    rules = catalog_rules()
    schema = inventory_schema.load_schema()
    store = read_store(inventory_dir(inventory_schema.NEWEST))
    seeder = facility_seed.Seeder(facility.Registry.from_repository(schema.editions))

    def facility_of(rule: dict) -> str | None:
        band = schema.split(store.get(rule["id"], {}).get("editions", ""), schema.editions_sep)
        return seeder.propose(rule, band).facility

    records = seed(rules, decisions_of(), facilities=facility_of)
    if args.review:
        text = {r["id"]: r["text"] for r in rules}
        for rec in records:
            if rec.get("restricts") == "no" or rec.get("identified-as") == "other" or "sets-exception" in rec:
                fields = "\t".join(rec.get(f, "-") for f in ("restricts", "identified-as", "sets-exception"))
                print(f"{rec['rule-id']}\t{fields}\t{' '.join(text[rec['rule-id']].split())[:240]}")
        return 0
    if args.check:
        problems = drift(records, store, {r["id"]: r["text"] for r in rules})
        split = lambda v: schema.split(v, schema.editions_sep)  # noqa: E731
        problems += facility.problems(store, seeder.registry, split)
        problems += [p.finding for r in rules if (p := seeder.propose(r, split(store.get(r["id"], {}).get("editions", "")))).firm
                     and p.finding]
        for p in problems:
            print(f"  {p}")
        print(f"{VERDICT}{'RED' if problems else 'GREEN'} ({len(records)} rows, {len(problems)} differ from the seed and "
              f"{DECISIONS.name}; the cure is `row_fields.py --batch` and record_verdicts)")
        return 1 if problems else 0
    if args.batch:
        # A record that omits a field keeps the row's value (record_verdicts.merged), so a `no` writes its cited words
        # empty: a row whose decision turns from `yes` to `no` loses its words with it.
        written = [{**r, **{by: "" for flag, by in BY.items() if r.get(flag) == "no"}} for r in records]
        args.batch.write_text(json.dumps({"batch": "row-fields", "records": written}, indent=1) + "\n", encoding="utf-8",
                              newline="\n")
        yes = sum(r.get("restricts") == "yes" for r in records)
        sets = sum(r.get("sets-exception") == "yes" for r in records)
        print(f"wrote {len(records)} record(s), {yes} restrict, {sets} set an exception condition -> {args.batch}")
        return 0
    ap.print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
