#!/usr/bin/env python3
"""The row fields of the 2023 inventory: `restricts`, `restricts-by`, `identified-as`, `enumerates` (kb/Work PB4688).

    python scripts/spec/row_fields.py --batch <out.json> [--decisions <file.json>]   # the seed, as a record_verdicts batch
    python scripts/spec/row_fields.py --review                                       # the rows the lexical pass calls `no`

DESIGN-conformance-suite.md section 6.1 decides three row fields once, because a row holds a `rule-digest` and not its text,
and `obligations.py` derives each row's obligations from them. The schema's `row-fields` object is their one rule
(`Schema.row_fields`, asked by the view: a rule of the kind without its field is refused). This module proposes them:

  restricts      SR, FMT  a lexical pass over the rule's text: `yes` where it carries a restricting form (RESTRICTING, in
                          order; the first that matches is the words cited in `restricts-by`), otherwise `no`. An FMT row
                          restricts by its notation (its words are `general format`). The pass is a SEED: a row it gets wrong
                          is corrected in the `--decisions` file, never by loosening a pattern around one row.
  identified-as  SR, FMT  from the heading the rule stands under in the spec text: SR under `Syntax rules` is `syntax-rule`,
                          FMT under `General format(s)` is `general-format`; any other placement is `other` unless the
                          decisions file says the standard states the rule as a syntax rule.
  enumerates     DOC      `none`, or the values `conformance-suite/implementor-defined.json` lists for the item (section 3.3).

A decisions file is `{"<rule-id>": {"<field>": "<value>", ...}}`: the reviewer's word over the seed for that row.
"""
from __future__ import annotations

import argparse
import functools
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import inventory_schema  # noqa: E402
import spec_headings  # noqa: E402  (the one general-format heading pattern)
import spec_pdf  # noqa: E402  (the one locator of a transcription)

IMPLEMENTOR_DEFINED = REPO / "conformance-suite" / "implementor-defined.json"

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


SYNTAX_RULES = re.compile(r"Syntax rules?")


def restricting_words(text: str) -> str:
    """The words of the first restricting form `text` carries (lower-case, whitespace as one space), or ''."""
    for pattern in RESTRICTING:
        if m := pattern.search(text):
            return " ".join(m.group(0).lower().split())
    return ""


@functools.cache
def headings() -> dict[str, str]:
    """The spec text's subclause number to its heading."""
    found: dict[str, str] = {}
    for line in spec_pdf.markdown().read_text(encoding="utf-8").splitlines():
        if m := re.match(r"#+\s+((?:\d+|[A-Z])(?:\.\d+)*)\s+(.*)", line):
            found[m.group(1)] = m.group(2).strip()
    return found


def identity(rule: dict, heads: dict[str, str], restricts: bool) -> str:
    """`identified-as` of an SR or FMT rule from the heading its section carries."""
    heading = heads.get(rule["section"], "")
    if rule["kind"] == "SR":
        if SYNTAX_RULES.fullmatch(heading):
            return "syntax-rule"
        # A rule the catalog types SR outside a Syntax rules heading (65 of them: clauses 5 to 9, 14.7 and 14.8, the
        # conformance rules of parameters). It is a rule of syntax when it constrains what a program may contain, which a
        # processor can check without running it (`restricts`); a rule that only describes, permits or equates is `other`.
        return "syntax-rule" if restricts else "other"
    return "general-format" if spec_headings.GENERAL_FORMAT_TITLE.fullmatch(heading) else "other"


def enumerated() -> dict[str, str]:
    """`DOC-A.1-<n>` to the values implementor-defined.json lists for the item."""
    items = json.loads(IMPLEMENTOR_DEFINED.read_text(encoding="utf-8")).get("items", {}) if IMPLEMENTOR_DEFINED.is_file() else {}
    return {e["row"]: ",".join(e["values"]) for e in items.values()}


def seed(rules: list[dict], decisions: dict[str, dict[str, str]], heads: dict[str, str] | None = None,
         values: dict[str, str] | None = None) -> list[dict[str, str]]:
    """One record per SR, FMT and DOC rule: the lexical seed, then the reviewer's decisions over it. `heads` and `values`
    are the spec's headings and implementor-defined.json's enumerated values, read when not given."""
    heads = headings() if heads is None else heads
    values = enumerated() if values is None else values
    records = []
    for rule in rules:
        kind, rid = rule["kind"], rule["id"]
        if kind in ("SR", "FMT"):
            words = "general format" if kind == "FMT" else restricting_words(rule["text"])
            rec = {"restricts": "yes" if words else "no", "restricts-by": words}
            rec.update({k: v for k, v in decisions.get(rid, {}).items() if k in ("restricts", "restricts-by")})
            rec["identified-as"] = identity(rule, heads, rec["restricts"] == "yes")
        elif kind == "DOC":
            rec = {"enumerates": values.get(rid, "none")}
        else:
            continue
        rec.update(decisions.get(rid, {}))
        if rec.get("restricts") == "no":
            rec["restricts-by"] = ""
        records.append({"rule-id": rid, **{k: v for k, v in rec.items() if v != ""}})
    return records


def catalog_rules() -> list[dict]:
    return inventory_schema.NEWEST.rules()


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--batch", type=pathlib.Path, help="write the seed as a record_verdicts batch")
    ap.add_argument("--decisions", type=pathlib.Path, help="the reviewer's word over the seed, per rule id")
    ap.add_argument("--review", action="store_true", help="print each SR the pass calls `no`, and each SR or FMT placed `other`")
    args = ap.parse_args(argv)
    decisions = json.loads(args.decisions.read_text(encoding="utf-8")) if args.decisions else {}
    records = seed(catalog_rules(), decisions)
    if args.review:
        text = {r["id"]: r["text"] for r in catalog_rules()}
        for rec in records:
            if rec.get("restricts") == "no" or rec.get("identified-as") == "other":
                print(f"{rec['rule-id']}\t{rec.get('restricts', '-')}\t{rec.get('identified-as', '-')}\t{' '.join(text[rec['rule-id']].split())[:240]}")
        return 0
    if args.batch:
        args.batch.write_text(json.dumps({"batch": "pb4688-row-fields", "records": records}, indent=1) + "\n", encoding="utf-8", newline="\n")
        yes = sum(r.get("restricts") == "yes" for r in records)
        print(f"wrote {len(records)} record(s), {yes} restrict -> {args.batch}")
        return 0
    ap.print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
