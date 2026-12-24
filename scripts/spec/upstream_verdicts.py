#!/usr/bin/env python3
"""APPLY THE JUDGES' VERDICTS ON A SECOND COMPILER'S FAILURES: write each failure's cause and links, and one upstream record for
each defect that has none.

    python scripts/spec/upstream_verdicts.py DIR [--dry-run] [--compiler gnucobol]

DIR holds the slices handed out (`slice-NN.json`: `{"clusters": [{"tests": [{"edition", "test"}]}]}`) and, in `DIR/verdicts/`, a
file of the same name for each slice that is judged:

    {"slice": NN,
     "runs": [{"edition", "test", "category", "note" or "key", "why"[, "citation"][, "refuted_by"]}],
     "new": [{"key", "title", "class", "rule", "quote", "program", "v320", "v33dev"[, "in_v33dev"][, "refuted_by"]
              [, "edition"][, "expected"][, "ours"][, "command"]}]}

A run's `note` and `key` are each one name or a list, and a run may have both: a failure can show several defects. An
`edition` of "2023" says that the facility is new in 2023, as a `not-claimed` run that names the key does. `expected`, `ours` and
`command` are text for the record's Expected result, Our compiler and Environment sections.

`DIR/verdicts-extra.json`, when it is there, is a list of `new` entries that no run shows: defects a judge met beside the runs. Each
gets its record like the others.

    category           the failure's cause                 its links
    known              gnucobol-nonconformance             `note` (and `key`)
    new                gnucobol-nonconformance             `key` (and `note`)
    not-claimed        gnucobol-edition-unclaimed          `note` or `key`, each a record of edition 2023; with neither it is
                                                           applied, listed, and stays owed as a failure without a link
    test-nonportable   non-portable-test                   none
    our-error          wiseowl-expectation-defect          none
    undecided          unchanged: it stays owed            none

THE CITATION of a failure that is the compiler's is of its own edition's text: the run's own `citation`, else the one its record
holds, else the rule of its test that is a rule of that edition, else the `rule` of its new record when that is of the edition.

NOTHING IS WRITTEN UNLESS EVERYTHING HOLDS (`problems_of`), over all the slices together: a judged slice names each of its runs
and no other; a run judged twice is judged alike; every key has one entry, or a record an earlier application wrote, and every
entry of a slice a run; a `new` has a title, a class, a program, what each version does, and a quotation `cite.py --check` finds under its rule; one of class wrong-output, crash or
accepts-forbidden-source, and every `our-error`, has the second reader who failed to overturn it (`refuted_by`); and `in_v33dev`
(true, false, "fixed" for false, or "different" for a defect the development build has and 3.2.0 does not), or a `v33dev` that opens
with "same", "the same" or "not tried", says whether the development build has the defect.

A RUN THAT IS NO FAILURE ANY MORE (the test does not apply to the compiler since its header states an optional element, or it
passes) is left out and counted by its verdict, and a key that only such runs name gets no record and is listed.
A second application of the same files changes nothing: a key's record is found by its `source`, which ends with the key.
"""
from __future__ import annotations

import argparse
import collections
import datetime
import json
import pathlib
import re
import sys
from typing import Any

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import citation  # noqa: E402
import cite  # noqa: E402
import work  # noqa: E402
import work_upstream  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

sys.path.append(str(work_upstream.SUITE / "harness"))
import measurements  # noqa: E402

TOOL = "=== UPSTREAM VERDICTS: "
CAUSE = {"known": measurements.NONCONFORMANCE, "new": measurements.NONCONFORMANCE, "not-claimed": measurements.EDITION_UNCLAIMED,
         "test-nonportable": measurements.NON_PORTABLE, "our-error": "wiseowl-expectation-defect"}
UNDECIDED = "undecided"
#: The classes a second reader tries to overturn before they count: what cobc does is wrong, not merely missing.
REFUTED = frozenset({"wrong-output", "crash", "accepts-forbidden-source"})
RELEASE, DEVELOPMENT = "3.2.0", "3.3-dev r5751"
#: The first number of the block these records take, which no other lane allocates from.
FIRST_ID = 8600
#: How a run and a citation spell the 1985 edition: the suite's 85, the standard, and its amendments of 1989 and 1993.
OF_1985 = frozenset({"85", "1985", "1989", "1993"})
#: The file of the entries no run shows, beside the slices.
EXTRA = "verdicts-extra.json"
NEW_FIELDS = ("key", "title", "class", "rule", "quote", "program", "v320", "v33dev")
KEY = re.compile(r"[\w.-]+")


def names(value: Any) -> list[str]:
    """A field that is one name, a list of them, or absent."""
    return [] if not value else [value] if isinstance(value, str) else list(value)


def read(directory: pathlib.Path) -> tuple[dict[str, dict[str, Any]], dict[str, set[tuple[str, str]]]]:
    """`(the verdict files, the runs of each slice that has one)`, by the slice file's name; the entries no run shows stand as the
    file `EXTRA`, a slice of no runs."""
    verdicts = {p.name: json.loads(p.read_text(encoding="utf-8")) for p in sorted((directory / "verdicts").glob("*.json"))}
    slices = {}
    for name in verdicts:
        held = json.loads((directory / name).read_text(encoding="utf-8")) if (directory / name).is_file() else {"clusters": []}
        slices[name] = {(t["edition"], t["test"]) for c in held["clusters"] for t in c["tests"]}
    if (directory / EXTRA).is_file():
        slices[EXTRA] = set()
        verdicts[EXTRA] = {"runs": [], "new": json.loads((directory / EXTRA).read_text(encoding="utf-8"))}
    return verdicts, slices


def in_development(new: dict[str, Any]) -> bool | None | str:
    """Whether the development build has a new record's defect, None when it was not tried, or a string that says what is missing."""
    if (stated := {"fixed": False, "different": True}.get(new.get("in_v33dev"), new.get("in_v33dev"))) in (True, False):
        return stated
    said = str(new.get("v33dev", "")).strip().lower()
    if said.startswith(("same", "the same")):
        return True
    if said.startswith("not tried"):
        return None
    return "v33dev opens with neither \"same\" nor \"not tried\", and in_v33dev is not stated"


def in_release(new: dict[str, Any]) -> bool:
    """Whether 3.2.0 has a new record's defect: an entry says "different" of the development build when only that build has it."""
    return new.get("in_v33dev") != "different"


def problems_of(verdicts: dict[str, dict[str, Any]], slices: dict[str, set[tuple[str, str]]], recorded: frozenset[str] = frozenset(),
                quotes: bool = True) -> list[str]:
    """Everything that keeps the verdict files from being applied (the module docstring), each line naming its file. `recorded`
    holds the keys that have a record already; `quotes=False` leaves out the look into the texts of the standard."""
    out: list[str] = []
    seen: dict[tuple[str, str], tuple[str, Any]] = {}
    entries: dict[str, tuple[str, dict[str, Any]]] = {}
    used: set[str] = set()
    for name, body in verdicts.items():
        judged = set()
        for r in body.get("runs", ()):
            at = (str(r.get("edition")), str(r.get("test")))
            where, category = f"{name} {at[0]} {at[1]}", r.get("category")
            judged.add(at)
            answer = (category, sorted(names(r.get("note"))), sorted(names(r.get("key"))))
            if at in seen and seen[at][1] != answer:
                out.append(f"{where}: judged {answer[0]} {answer[1] + answer[2]}, and {seen[at][0]} judges it "
                           f"{seen[at][1][0]} {seen[at][1][1] + seen[at][1][2]}")
            seen.setdefault(at, (name, answer))
            used |= set(answer[2])
            if category not in CAUSE and category != UNDECIDED:
                out.append(f"{where}: category {category!r} is not one of {', '.join([*CAUSE, UNDECIDED])}")
            elif not str(r.get("why", "")).strip():
                out.append(f"{where}: no why")
            elif category in ("known", "new") and not answer[1 if category == "known" else 2]:
                out.append(f"{where}: {category} with no {'note' if category == 'known' else 'key'}")
            elif category not in ("known", "new", "not-claimed") and (answer[1] or answer[2]):
                out.append(f"{where}: {category} names a record, and it shows no defect of the compiler")
            elif category == "our-error" and not str(r.get("refuted_by") or "").strip():
                out.append(f"{where}: our-error with no refuted_by: a second reader tries to overturn it first")
        missing, extra = sorted(slices[name] - judged), sorted(judged - slices[name])
        out += [f"{name}: {len(tests)} run(s) {what}, the first {tests[0][0]} {tests[0][1]}"
                for tests, what in ((missing, "of the slice have no verdict"), (extra, "judged that the slice does not hold")) if tests]
        for new in body.get("new", ()):
            where = f"{name} new {new.get('key')!r}"
            if lacking := [f for f in NEW_FIELDS if not str(new.get(f) or "").strip()]:
                out.append(f"{where}: no {', '.join(lacking)}")
                entries.setdefault(str(new.get("key")), (name, new))
                continue
            if new["key"] in entries:
                if entries[new["key"]][1] != new:
                    out.append(f"{where}: {entries[new['key']][0]} defines the key otherwise")
                continue
            entries[new["key"]] = (name, new)
            if not KEY.fullmatch(new["key"]):
                out.append(f"{where}: a key is of letters, digits, hyphens, dots and underscores")
            if new["class"] not in work.UPSTREAM_CLASSES:
                out.append(f"{where}: class {new['class']!r} is not one of {', '.join(work.UPSTREAM_CLASSES)}")
            if new["class"] in REFUTED and not str(new.get("refuted_by") or "").strip():
                out.append(f"{where}: class {new['class']} with no refuted_by: a second reader tries to overturn it first")
            if isinstance(why := in_development(new), str):
                out.append(f"{where}: {why}")
            if new["program"].count("\n") + 1 > work.UPSTREAM_MAX_FENCE_LINES:
                out.append(f"{where}: a program of more than {work.UPSTREAM_MAX_FENCE_LINES} lines is no smallest program")
            if quotes and (why := quotation_problem(new["rule"], new["quote"])):
                out.append(f"{where}: {why}")
    out += [f"{key!r} is a run's key and no entry of `new`, and no record has it" for key in sorted(used - set(entries) - recorded)]
    out += [f"{name} new {key!r}: no run names it" for key, (name, _) in sorted(entries.items()) if key not in used and name != EXTRA]
    return out


def quotation_problem(rule: str, quote: str) -> str | None:
    """Why `cite.py --check` refuses the quotation, or None."""
    try:
        code, lines = cite.check(citation.parse(rule), quote)
    except citation.CitationError as e:
        return f"{rule!r} is no citation: {e}"
    return " ".join(line.strip() for line in lines) if code else None


def record_text(nid: str, new: dict[str, Any], shown_by: set[tuple[str, str]], source: str, request: bool, filed: str) -> str:
    """The upstream record of one `new` entry, meeting `work.upstream_problems`' bar with what the judges established and saying
of the rest that it is not done. `shown_by` holds the runs that show it: `editions` is theirs and the cited rule's."""
    cited = citation.parse(new["rule"])
    tests = sorted({t for _, t in shown_by})
    there = in_development(new)
    gone = there is False
    title = re.sub(r"\s+", " ", new["title"]).strip()
    q = json.dumps
    versions = [v for v, has in ((RELEASE, in_release(new)), (DEVELOPMENT, there)) if has is True]
    status = "fixed-upstream" if gone else "unreported"
    shown = ", ".join(f"`{t}`" for t in tests[:5]) + (f" and {len(tests) - 5} more" if len(tests) > 5 else "")
    edition = work.UPSTREAM_FEATURE_EDITION if request else "2014" if str(cited.edition) == "2023" else "1985" if str(cited.edition) in OF_1985 else str(cited.edition)
    named = {str(cited.edition), edition, *(e for e, _ in shown_by)}
    editions = sorted({1985 if e in OF_1985 else int(e) for e in named})
    head = f"""---
title: {q(f'{nid} - {title}', ensure_ascii=False)}
id: {nid}
kind: upstream
status: {'retired' if gone else 'open'}
severity: MINOR
area: tooling/upstream
wrong_answer: {str(new['class'] == 'wrong-output').lower()}
crashes: {str(new['class'] == 'crash').lower()}
silent: false
rejects_legal_source: {str(new['class'] == 'rejects-legal-source').lower()}
under_rejects: false
process_only: true
blocked_by: []
cluster: []
tier: []
spec_refs: [{q(cited.locator)}]
inventory_rows: []
closes_rows: []
related: [PB3838]
filed: {filed}
source: {q(source, ensure_ascii=False)}
tags: [upstream, gnucobol, {new['class']}]
editions: {q(editions)}
upstream_project: GnuCOBOL
upstream_version: {versions[0]}
upstream_in: {q(versions)}
upstream_not_in: {q([v for v, has in ((RELEASE, in_release(new)), (DEVELOPMENT, there)) if has is False])}
upstream_class: {new['class']}
upstream_status: {status}
upstream_edition: {edition}
"""
    if gone:
        head += f"upstream_ref: {q(f'{DEVELOPMENT} does not show it')}\n"
    refuted = f"\n\nSecond reader: {new['refuted_by']}" if new.get("refuted_by") else ""
    return head + f"""---

# {nid} - {title}

## Minimal test case

```cobol
{new['program'].strip(chr(10))}
```

## Environment

`cobc (GnuCOBOL) {RELEASE}`{'' if there is None else f' and {DEVELOPMENT}'} under WSL2 Ubuntu{f"; {new['command']}" if new.get('command') else ''}.

## Observed result

- {RELEASE}: {new['v320'].strip()}
- {DEVELOPMENT}: {new['v33dev'].strip()}{refuted}

## Expected result

{citation.render(cited)}: "{re.sub(chr(10), ' ', new['quote']).strip()}"{(chr(10) * 2 + new['expected'].strip()) if new.get('expected') else ''}

## Our compiler

{new.get('ours') or (f'WiseOwl COBOL passes the conformance tests that show it: {shown}.' if shown else 'No conformance test shows it.')}

## Fix site

Not read in GnuCOBOL's source.

## Upstream state

{'Fixed in the development line: ' + DEVELOPMENT + ' does not show it.' if gone else 'Not reported. The tracker was not searched for it.'}

## Draft issue

**Title:** {title}

No text is drafted.
"""


def edition_rule(test_rules: dict[str, tuple[str, ...]], rows: dict[str, dict[str, dict]], edition: str, test: str) -> str | None:
    """The citation of the first rule of `edition`'s catalog the test's header names, or None."""
    import place_witnesses  # noqa: PLC0415  (it loads the suite's generator)

    row = next((rows[edition][r] for r in test_rules.get(test, ()) if r in rows[edition]), None)
    if row is None:
        return None
    # a row of the 1989 amendment carries its own citation, so the year named here is the edition's
    return place_witnesses.row_citation({**row, "rule-id": row["id"]}, {"85": 1985}.get(edition) or int(edition))


def standing(verdicts: dict[str, dict[str, Any]], record: dict[str, Any]) -> tuple[dict[str, dict[str, Any]], collections.Counter, list[str]]:
    """`(the verdict files with the runs the record holds a failure of on some version and the `new` entries those name, how many
    other runs there are by the verdict recorded, the keys only those others name)`."""
    failing = {(e, t) for _, e, body in measurements.bodies(record) for t in body["failures"]}
    gone: collections.Counter = collections.Counter()
    out: dict[str, dict[str, Any]] = {}
    for name, body in verdicts.items():
        runs = [r for r in body.get("runs", ()) if (r["edition"], r["test"]) in failing]
        gone.update({(r["edition"], r["test"]): (record["editions"].get(r["edition"]) or {"verdicts": {}})["verdicts"].get(r["test"], "no verdict")
                     for r in body.get("runs", ()) if (r["edition"], r["test"]) not in failing}.values())
        out[name] = {**body, "runs": runs}
    used = {k for body in out.values() for r in body["runs"] for k in names(r.get("key"))} | {
        n["key"] for n in verdicts.get(EXTRA, {}).get("new", ())}
    left = sorted({n["key"] for body in verdicts.values() for n in body.get("new", ())} - used)
    return {name: {**body, "new": [n for n in body.get("new", ()) if n["key"] in used]} for name, body in out.items()}, gone, left


def suite_rules() -> tuple[dict[str, tuple[str, ...]], dict[str, dict[str, dict]]]:
    """`(the rules each test's header names, the catalog rows of each edition by id)` of the committed suite."""
    import generate  # noqa: PLC0415

    inputs, _ = generate.repository_inputs()
    reader = generate.Reader(generate.SUITE, inputs)
    reader.read_tree()
    return ({c.test_id: c.rules for c in reader.cases},
            {ed.spelling: {r["id"]: r for r in ed.rules()} for ed in inputs.schema.all_editions if ed.held})


def judgements(verdicts: dict[str, dict[str, Any]], record: dict[str, Any], ids: dict[str, str], rules, rows) -> tuple[list[dict[str, Any]], list[str]]:
    """`(measurements.judge's judgements, the runs whose record would be refused, each with the reason)`: one per
    run whose category states a cause, its links the notes it names and the records (`ids`) of its keys."""
    entries = {n["key"]: n for body in verdicts.values() for n in body.get("new", ())}
    out: dict[tuple[str, str], dict[str, Any]] = {}
    uncited: list[str] = []
    for name, body in verdicts.items():
        for r in body.get("runs", ()):
            edition, test = r["edition"], r["test"]
            if r["category"] == UNDECIDED or (edition, test) in out:
                continue
            j: dict[str, Any] = {"edition": edition, "test": test, "cause": CAUSE[r["category"]]}
            if j["cause"] in measurements.COMPILER_CAUSES:
                form = measurements.CITATIONS[edition]
                held = (record["editions"].get(edition) or {"failures": {}})["failures"].get(test, {})
                known = [r.get("citation"), held.get("citation"), edition_rule(rules, rows, edition, test),
                         *(entries[k]["rule"] for k in names(r.get("key")) if k in entries)]
                j["citation"] = next((c for c in known if c and form.match(c)), None)
                if linked := measurements.sorted_ids([*names(r.get("note")), *(ids[k] for k in names(r.get("key")))]):
                    j[measurements.DEFECTS] = linked   # a failure with no record states no link, and stays owed
                if j["citation"] is None:
                    uncited.append(f"{name} {edition} {test}: no citation of the {edition} text is known: the verdict states its `citation`")
                elif why := measurements.failure_problem(edition, {"bucket": held.get("bucket", ""), **{k: j[k] for k in j if k not in ("edition", "test")}}):
                    uncited.append(f"{name} {edition} {test}: {why}")   # what `measurements.judge` refuses, said by a dry run too
            out[edition, test] = j
    return list(out.values()), uncited


def recorded_keys(items: list[dict]) -> dict[str, str]:
    """`{key: the id of the record an earlier application wrote for it}`, read from the records' `source`."""
    return {m.group(1): it["id"] for it in items if it.get("kind") == "upstream"
            and (m := re.search(rf"\bkey ({KEY.pattern})\Z", str(it.get("source", ""))))}


def assign(keys: list[str], held: dict[str, str], taken: set[int]) -> tuple[dict[str, str], set[str]]:
    """`({key: its record's id}, the keys that need a record)`: a key with a record (`held`) keeps it, and the others take the
    next free numbers from FIRST_ID."""
    ids, fresh, n = {}, set(), FIRST_ID
    for key in keys:
        if key in held:
            ids[key] = held[key]
            continue
        while n in taken:
            n += 1
        taken.add(n)
        ids[key] = f"PB{n}"
        fresh.add(key)
    return ids, fresh


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("directory", type=pathlib.Path, help="holds slice-NN.json and verdicts/slice-NN.json")
    ap.add_argument("--compiler", default="gnucobol")
    ap.add_argument("--dry-run", action="store_true", help="check everything and write nothing")
    a = ap.parse_args(argv)
    verdicts, slices = read(a.directory)
    if not verdicts:
        print(f"{TOOL}ERROR — {a.directory / 'verdicts'} holds no verdict file ===")
        return 2
    items = work.load()
    held = recorded_keys(items)
    bad = problems_of(verdicts, slices, frozenset(held))
    record = measurements.readable(work_upstream.SUITE, a.compiler)
    gone, left = collections.Counter(), []
    if not bad:
        verdicts, gone, left = standing(verdicts, record)
    runs = {(r["edition"], r["test"]): r for body in verdicts.values() for r in body.get("runs", ())}
    entries = {n["key"]: (name, n) for name, body in verdicts.items() for n in body.get("new", ()) if n.get("key")}
    if not bad:
        used = sorted({k for r in runs.values() for k in names(r.get("key"))} | {n["key"] for n in verdicts.get(EXTRA, {}).get("new", ())})
        ids, fresh = assign(used, held, {int(m.group()[2:]) for p in work.WORK.glob("PB*.md") if (m := re.match(r"PB\d+", p.name))})
        rules, rows = suite_rules()
        judged, bad = judgements(verdicts, record, ids, rules, rows)
        by_id = {it.get("id"): it for it in items}
        requests = {k for r in runs.values() if r["category"] == "not-claimed" for k in names(r.get("key"))} | {
            k for k, (_, new) in entries.items() if str(new.get("edition")) == work.UPSTREAM_FEATURE_EDITION}
        for nid in sorted({n for r in runs.values() for n in names(r.get("note"))}):
            if not work_upstream.is_record_of(by_id.get(nid), a.compiler) or by_id[nid].get("upstream_status") == "withdrawn":
                bad.append(f"{nid} is no upstream record of {a.compiler} that a failure can show")
        bad += [f"new {k!r}: a facility of an edition not claimed is of class feature-missing" for k in sorted(requests & fresh)
                if entries[k][1]["class"] != "feature-missing"]
    if bad:
        for line in bad:
            print(f"  {line}")
        print(f"{TOOL}REFUSED — {len(bad)} problem(s), nothing written ===")
        return 1
    if gone:
        print(f"  no failure any more, left out: {', '.join(f'{n} {v}' for v, n in sorted(gone.items()))}")
    for key in left:
        print(f"  NO RECORD WRITTEN: no failure shows {key} any more")
    undecided = [r for r in runs.values() if r["category"] == UNDECIDED]
    for r in undecided:
        print(f"  undecided: {r['edition']} {r['test']}: {r['why']}")
    for r in runs.values():
        if r["category"] == "our-error":
            print(f"  OUR ERROR: {r['edition']} {r['test']}: {r['why']}")
        elif r["category"] == "not-claimed" and not names(r.get("note")) + names(r.get("key")):
            print(f"  NO RECORD: {r['edition']} {r['test']}: {r['why']}")
    changed = 0
    if not a.dry_run:
        changed = measurements.judge(work_upstream.SUITE, a.compiler, judged)
        for key in sorted(fresh):
            shown_by = {at for at, r in runs.items() if key in names(r.get("key"))}
            text = record_text(ids[key], entries[key][1], shown_by, f"conformance-suite measurements of {a.compiler}, verdicts "
                               f"{entries[key][0]}, key {key}", key in requests, datetime.date.today().isoformat())
            (work.WORK / f"{ids[key]}.md").write_text(text, encoding="utf-8", newline="\n")
    print(f"{TOOL}{'WOULD APPLY' if a.dry_run else 'APPLIED'} — {len(set(verdicts) - {EXTRA})} slice(s), {len(runs)} run(s): {len(judged)} judged, "
          f"{len(undecided)} undecided; {len(fresh)} new record(s){'' if a.dry_run else f', {changed} measurement(s) changed'}; next `work.py "
          f"check`, `measurements.py owed --compiler {a.compiler} --lower` ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
