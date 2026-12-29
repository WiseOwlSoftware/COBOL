#!/usr/bin/env python3
"""The register of GnuCOBOL's faults: one record per fault, one register per edition of the standard.

    python scripts/spec/gnucobol_register.py --check                     # the records, the measurements' links and the registers
    python scripts/spec/gnucobol_register.py --write                     # the registers, from the records
    python scripts/spec/gnucobol_register.py --list [--json] [--top N]   # each record with the tests that show it, and the summary

A RECORD is `conformance-suite/gnucobol/records/<id>.md`: one departure of GnuCOBOL from the standard, one crash or one missing feature. Its
frontmatter is read by `work.parse_frontmatter`, the reader of the work register, and a paragraph added to a record is a file
in the folder of its id (`work.read_notes`). `KEYS` is every key a record may have:

    title, id                  the fault in one line; the id, which no note of kb/Work and no other record has (`work.py next-id`)
    editions                   the editions whose rules the fault breaks: the register of each lists the record
    spec_refs                  the clauses the expected result rests on, as clause numbers
    related, filed, source     other records and notes, the date, and what found the fault
    upstream_project           `GnuCOBOL`
    upstream_version           the version the record's program was run on
    upstream_in, _not_in       the versions seen with and without the fault; a version in neither was not tried
    upstream_class             what the fault does to a user (`CLASSES`)
    upstream_edition           the edition the report claims, one of `editions`; 2023 makes it a feature request, since no
                               version has a mode for that edition
    upstream_status            the state of the report (`STATUSES`)
    upstream_ref               the ticket, the revision or the version that shows the state; an unreported record has none

THE BAR (`record_problems`). A record is a report somebody can file, so its body holds, each in a section of its own (`SECTIONS`),
the smallest program, the environment with the command, the observed result, the expected result with its rule, what Wise Owl
COBOL does with the same program, the place in GnuCOBOL's source, the state of the report and the text of the issue. No fenced
block is longer than `MAX_FENCE_LINES`: the text of GnuCOBOL's own test suite is under the GPL and is not kept here. A record
that turns out to be no fault, or whose fault another record holds, is deleted.

THE REGISTERS `conformance-suite/gnucobol/<edition>.md` are written from the records alone (`render`), each complete for its edition: a fault of
several editions is one record and stands in several registers. `--check` refuses a register that is not what the records give.

THE LINK is written in one place, the failing test's measurement (`defects`, conformance-suite/harness/measurements.py,
DESIGN-conformance-suite.md section 5); a record lists no test, and this module counts them. `link_problems` refuses a link that
names no record, a record whose own text says the measured version does not have the fault, and a cause that disagrees with
the record's edition.

WHAT IS NO NONCONFORMANCE IS COUNTED APART. A failure of the cause `gnucobol-edition-unclaimed` shows a facility new in an
edition the project claims no mode for: a feature request. The summary counts such failures, linked and not, beside the
nonconformances and never among them, as it counts their records (`is_request`).

THE VERSIONS. A version is a release (`3.2.0`) or a development revision (`3.3-dev r5751`), so `upstream_in` and
`upstream_not_in` answer "is it in the release", "is it still in the development line" and "since when is it gone", and a
version measured later is one more entry.
"""
from __future__ import annotations

import argparse
import collections
import json
import pathlib
import re
import sys
from collections.abc import Iterable
from typing import Any

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import citation  # noqa: E402  (the one citation format and its parser)
import work  # noqa: E402  (the one frontmatter reader, and the ids of both registers)
import work_editions  # noqa: E402  (the editions a text cites)
from standard_streams import ensure_utf8  # noqa: E402

RECORDS = work.GNUCOBOL_RECORDS
SUITE = work.REPO / "conformance-suite"
TOOL = "=== GNUCOBOL REGISTERS: "
PROJECT = "GnuCOBOL"
KEYS = ("title", "id", "editions", "spec_refs", "related", "filed", "source", "upstream_project", "upstream_version", "upstream_in",
        "upstream_not_in", "upstream_class", "upstream_status", "upstream_edition", "upstream_ref")
#: What a fault does to a user, the worst first, with the heading of its records in a register.
CLASSES = {
    "crash": "Crashes",
    "wrong-output": "Wrong results",
    "accepts-forbidden-source": "Source the standard forbids, accepted without a message",
    "rejects-legal-source": "Source the standard allows, refused",
    "not-implemented-at-run-time": "Compiled, and not implemented at run time",
    "feature-missing": "Missing features",
}
UNREPORTED = "unreported"
#: The state of the report, with its words in a register. `duplicate`: the project already had a ticket that holds the fault.
STATUSES = {UNREPORTED: "not reported", "reported": "reported", "fixed-upstream": "fixed", "declined": "declined",
            "duplicate": "known to the project"}
#: The edition no version of GnuCOBOL claims: a record of it is a feature request, never a defect.
FEATURE_EDITION = "2023"
#: The heading of the feature requests in the register of `FEATURE_EDITION`.
REQUESTS = f"Facilities new in COBOL {FEATURE_EDITION}, for which no version has a mode"
#: The body sections of the bar, by the words each `## ` heading opens with.
SECTIONS = ("Minimal test case", "Environment", "Observed result", "Expected result", "Our compiler",
            "Fix site", "Upstream state", "Draft issue")
#: The longest fenced block a record may carry: the smallest program is a few dozen lines, and a longer block is a program
#: taken from GnuCOBOL's own test suite.
MAX_FENCE_LINES = 60
#: The `## Draft issue` section is the text that is published, so it opens with its one-line title, `**Title:** ...`, and a
#: blank line: an instruction ahead of it, or a title on two lines, would be copied into the issue.
_DRAFT_TITLE = re.compile(r"\A\s*\*\*Title:\*\*[ \t]+\S[^\n]*\n[ \t]*(\n|\Z)")
#: A correction is applied where it belongs. This phrase announces one that stands beside the text it contradicts, which
#: whoever files the issue would copy.
_UNAPPLIED_CORRECTION = re.compile(r"this paragraph governs", re.IGNORECASE)
#: A fence line: a run of three or more backticks or tildes (CommonMark 0.31 section 4.5), with whatever follows it. Any
#: indentation is accepted, so a fence inside a list item counts too.
_FENCE = re.compile(r"^[ \t]*(?P<run>`{3,}|~{3,})(?P<rest>.*)$")
_SECTION_HEADING = re.compile(r"^(#{1,2})[ \t]+(.*?)\s*$")
_SPEC_REF = re.compile(r"\A[0-9A-Z][0-9A-Za-z.]*\Z")


# ── a record ─────────────────────────────────────────────────────────────────────────────────────────────────────────

def fenced_blocks(body: str) -> tuple[set[int], list[tuple[int, bool]]]:
    """`(the indexes of the lines a fenced block opens, holds or closes, every block as (its line count, whether it closed))`.

    A fence opens on three or more backticks or tildes (a backtick fence's info string holds no backtick) and closes only on a
    run of the same character at least as long with nothing after it (CommonMark 0.31 section 4.5). A block still open at the
    end of the body is reported, unclosed, with its lines so far."""
    inside: set[int] = set()
    blocks: list[tuple[int, bool]] = []
    run: str | None = None
    held = 0
    for i, line in enumerate(body.splitlines()):
        m = _FENCE.match(line)
        if run is None:
            if m and not (m["run"][0] == "`" and "`" in m["rest"]):
                run, held = m["run"], 0
                inside.add(i)
            continue
        inside.add(i)
        if m and m["run"][0] == run[0] and len(m["run"]) >= len(run) and not m["rest"].strip():
            blocks.append((held, True))
            run = None
        else:
            held += 1
    if run is not None:
        blocks.append((held, False))
    return inside, blocks


def body_sections(body: str) -> dict[str, str]:
    """The `## ` sections of a body as `{heading text: the lines under it up to the next heading of level 1 or 2}`; a `#` line
    inside a fenced block is no heading."""
    fenced, _ = fenced_blocks(body)
    out: dict[str, list[str]] = {}
    cur: str | None = None
    for i, line in enumerate(body.splitlines()):
        if i not in fenced and (h := _SECTION_HEADING.match(line)):
            cur = h.group(2) if len(h.group(1)) == 2 else None
            if cur is not None:
                out.setdefault(cur, [])
            continue
        if cur is not None:
            out[cur].append(line)
    return {k: "\n".join(v) for k, v in out.items()}


def section_named(sections: dict[str, str], name: str) -> str | None:
    """The text of the `## ` section whose heading opens with `name`, whatever its case, or None."""
    return next((t for h, t in sections.items() if h.lower().startswith(name.lower())), None)


def record_problems(it: dict) -> list[str]:
    """What keeps one record from the bar (the module docstring): its keys, its fields, its editions and its body. Whether the
    clause it cites is the right one is for `cite.py --check` and a reader."""
    bad: list[str] = []

    def need(why: str) -> None:
        bad.append(f"{it['_file']}: the record {why}")

    if it.get("id") != it["_file"].removesuffix(".md"):
        need(f"has the id {it.get('id')!r}: a record's file is named by its id")
    for k in sorted(k for k in it if not k.startswith("_") and k not in KEYS):
        need(f"has the key `{k}`, which is none of a record's ({', '.join(KEYS)})")
    if it.get("upstream_project") != PROJECT:
        need(f"has upstream_project {it.get('upstream_project')!r}, not {PROJECT}")
    for k in ("title", "upstream_version"):
        if not isinstance(it.get(k), str) or not it[k].strip():
            need(f"has no `{k}`")
    for k, allowed in (("upstream_class", CLASSES), ("upstream_status", STATUSES),
                       ("upstream_edition", [str(y) for y in work.EDITIONS])):
        if it.get(k) not in allowed:
            need(f"has {k} {it.get(k)!r}, not one of {', '.join(allowed)}")
    if it.get("upstream_edition") == FEATURE_EDITION and it.get("upstream_class") != "feature-missing":
        need(f"claims edition {FEATURE_EDITION} with class {it.get('upstream_class')!r}: a behaviour only that edition requires is a "
             f"feature request (class `feature-missing`), never a defect of a version that claims an older -std")
    for why in [*edition_problems(it), *version_problems(it)]:
        need(why)
    refs = it.get("spec_refs")
    if not isinstance(refs, list) or not refs or not all(isinstance(r, str) and _SPEC_REF.match(r) for r in refs):
        need(f"has `spec_refs` {refs!r}: it names the clauses the expected result rests on, as clause numbers, each checked with "
             f"`python scripts/spec/cite.py --check`")
    status, ref = it.get("upstream_status"), it.get("upstream_ref")
    if status == UNREPORTED and ref:
        need(f"is `{UNREPORTED}` but carries upstream_ref {ref!r}")
    elif status in STATUSES and status != UNREPORTED and not ref:
        need(f"is `{status}` but has no `upstream_ref`: the ticket, the revision or the version that shows it")
    body = it.get("_body", "")
    sections = body_sections(body)
    for name in SECTIONS:
        text = section_named(sections, name)
        if text is None:
            need(f"has no `## {name}` section")
        elif not text.strip():
            need(f"has an empty `## {name}` section")
        elif name == "Draft issue" and not _DRAFT_TITLE.match(text):
            need("has a `## Draft issue` section that does not open with its one-line `**Title:** ...` followed by a blank line: "
                 "the section is the text published as the issue")
    if _UNAPPLIED_CORRECTION.search(body):
        need("states a correction that `governs` text it contradicts: apply the correction in place, in every section it touches")
    for n, closed in fenced_blocks(body)[1]:
        if not closed:
            need(f"has an unclosed fence ({n} lines to the end of the record)")
        if n > MAX_FENCE_LINES:
            need(f"carries a fenced block of {n} lines (the most is {MAX_FENCE_LINES}): the smallest program is shorter")
    return bad + work.frontmatter_errors(it)


def edition_problems(it: dict) -> list[str]:
    """What is wrong with a record's `editions`, as sentences that follow "the record": no list of distinct editions, the
    edition of the report missing, or one whose text the record cites missing, unless the record's newest recorded judgment
    (`work_editions.recorded`) holds exactly the value the frontmatter states."""
    declared, stated = work.declared_editions(it), it.get("editions")
    if not declared or len(declared) != len(stated):
        return [f"has editions {stated!r}: it lists the editions whose rules the fault breaks, each once, of {list(work.EDITIONS)}"]
    out, value = [], work_editions.render_value(declared)
    if it.get("upstream_edition") not in stated:
        out.append(f"has upstream_edition {it.get('upstream_edition')!r}, which its editions {value} do not name")
    missing = work_editions.cited(it) - declared
    if missing and work_editions.recorded(it) != declared:
        out.append(f"cites the text of {work_editions.render_value(missing)} and its editions are {value}: add the edition, or record "
                   f"why the fault breaks no rule of it (`work.py set-editions --work conformance-suite/gnucobol/records --from FILE`)")
    return out


# ── the versions ─────────────────────────────────────────────────────────────────────────────────────────────────────

IN, NOT_IN = "upstream_in", "upstream_not_in"
_VERSION = re.compile(r"\A(\d+)\.(\d+)(?:\.(\d+)|(?:-early)?-dev r(\d+))\Z")
_MEASURED = re.compile(r"\d+\.\d+(?:\.\d+|(?:-early)?-dev r\d+)")
#: The development line of 3.3 comes before every 3.3 release, so its patch number sorts below 0.
_DEVELOPMENT = -1


def version_key(version: str) -> tuple[int, int, int, int] | None:
    """The order of a version (`3.2.0` < `3.3-dev r5751` < `3.3-dev r5758` < `3.3.0`), or None for a spelling that is none."""
    m = _VERSION.match(version)
    if m is None:
        return None
    major, minor, patch, revision = m.groups()
    return (int(major), int(minor), _DEVELOPMENT if patch is None else int(patch), int(revision or 0))


def version_problems(it: dict) -> list[str]:
    """What is wrong with a record's `upstream_in` and `upstream_not_in`, as sentences that follow "the record": the lists,
    their spellings, a version in both, the version the repro ran on missing from the first, and a fix that names no version."""
    out = []
    lists = {k: it.get(k) for k in (IN, NOT_IN)}
    for k, v in lists.items():
        if not isinstance(v, list):
            out.append(f"has {k} {v!r}: it lists the versions, each a release (`3.2.0`) or a development revision "
                       f"(`3.3-dev r5751`), that a run showed {'with' if k == IN else 'without'} the defect")
        else:
            out += [f"names the version {x!r} in {k}, which is no release or development revision" for x in v
                    if version_key(x) is None]
    if out:
        return out
    if both := sorted(set(lists[IN]) & set(lists[NOT_IN])):
        out.append(f"names {', '.join(both)} in both {IN} and {NOT_IN}")
    if it.get("upstream_version") not in lists[IN]:
        out.append(f"has upstream_version {it.get('upstream_version')!r}, which {IN} does not name: the repro showed the defect there")
    if it.get("upstream_status") == "fixed-upstream" and not lists[NOT_IN]:
        out.append(f"is `fixed-upstream` and names no version without the defect in {NOT_IN}")
    return out


def has_defect(it: dict, version: str) -> bool | None:
    """Whether the record says `version` has the defect: what it says of the newest version it names that is not newer than
    `version`, or None when it names none."""
    at = version_key(version)
    known = [(key, True) for v in it.get(IN) or [] if (key := version_key(v))]
    known += [(key, False) for v in it.get(NOT_IN) or [] if (key := version_key(v))]
    older = [k for k in known if at is not None and k[0] <= at]
    return max(older)[1] if older else None


# ── the measured failures ────────────────────────────────────────────────────────────────────────────────────────────

def measured_failures(suite: pathlib.Path = SUITE) -> tuple[dict[str, dict[str, Any]], list[str]]:
    """`{compiler: {"version": the version its record is of, "versions": {version: what it measured}}}` for every compiler that
    records every verdict (measurements.py), the record's own version first; what a version measured is `{"failures": [(edition,
    test, its failure)], "passed": the (edition, test) pairs that did not fail, "unlocated": the pairs
    diagnosed away from the mark, which did neither, "unclassified", "unlinked", "requests unlinked": {edition: how many},
    "complete": the editions whose measurement is complete}`, `unlinked` being the nonconformances alone.
    And its problems: a record that does not load is `generate.py --check`'s to explain, and nothing here can be counted from it."""
    sys.path.append(str(SUITE / "harness"))
    import measurements  # noqa: PLC0415  (the suite's reader of its own records)

    out: dict[str, dict[str, Any]] = {}
    bad: list[str] = []
    for compiler, (raw, problems) in measurements.load_all(suite).items():
        if compiler in measurements.FAILURES_ONLY:
            continue
        if problems or raw is None:
            bad.append(f"conformance-suite/{measurements.DIRECTORY}/{compiler}: the record does not load "
                       f"(`python conformance-suite/harness/generate.py --check` says why)")
            continue
        named = _MEASURED.search(raw["version"])
        own = named.group() if named else raw["version"]
        versions: dict[str, dict[str, Any]] = {}
        for version, edition, body in measurements.bodies(raw):
            at = versions.setdefault(version or own, {"failures": [], "passed": set(), "unlocated": set(), "unclassified": {}, "unlinked": {},
                                                      "requests unlinked": {}, "complete": []})
            at["failures"] += [(edition, t, f) for t, f in body["failures"].items()]
            at["unlocated"] |= {(edition, t) for t in body.get("unlocated", ())}
            at["passed"] |= {(edition, t) for t in body["verdicts"] if t not in body["failures"]} - at["unlocated"]
            unclassified, unlinked = measurements.owed(body)
            requests = sum(body["failures"][t]["cause"] == measurements.EDITION_UNCLAIMED for t in unlinked)
            at["unclassified"][edition], at["unlinked"][edition] = len(unclassified), len(unlinked) - requests
            at["requests unlinked"][edition] = requests
            at["complete"] += [edition] if body.get(measurements.COMPLETE) else []
        out[compiler] = {"version": own, "versions": versions}
    return out, bad


def is_record_of(it: dict | None, compiler: str) -> bool:
    return bool(it) and str(it.get("upstream_project", "")).lower() == compiler


def link_problems(items: list[dict], measured: dict[str, dict[str, Any]]) -> list[str]:
    """Every link that does not hold: one line per record and reason, naming the first test and how many show it, so a renamed or
    deleted record is one problem and not one per test. A failure that several versions show is one judgement: each of its
    records says that one of those versions has the defect, and each of those versions has one of its defects."""
    import measurements  # noqa: PLC0415  (loaded by `measured_failures`)

    by_id = {it.get("id"): it for it in items}
    found: dict[str, list[str]] = {}
    for compiler, record in measured.items():
        judged: dict[tuple[str, str, str], tuple[dict[str, Any], list[str]]] = {}
        for version, at in record["versions"].items():
            for edition, test, failure in at["failures"]:
                if failure.get(measurements.DEFECTS):
                    judged.setdefault((edition, test, failure["bucket"]), (failure, []))[1].append(version)
        for (edition, test, _), (failure, versions) in judged.items():
            where = f"{compiler} {edition} {test}"
            ids = failure[measurements.DEFECTS]
            notes = [by_id.get(i) for i in ids]
            sound = True
            for nid, it in zip(ids, notes):
                if it is None:
                    why = f"{nid} is no record of conformance-suite/gnucobol"
                elif not is_record_of(it, compiler):
                    why = f"{nid} is no record of {compiler}"
                elif not any(has_defect(it, v) for v in versions):
                    why = (f"{nid} does not say that {' or '.join(versions)}, the version measured, has the defect "
                           f"({IN} {it.get(IN)}, {NOT_IN} {it.get(NOT_IN)})")
                else:
                    continue
                sound = False
                found.setdefault(why, []).append(where)
            if sound:
                for v in versions:
                    if all(has_defect(it, v) is False for it in notes):
                        found.setdefault(f"{v} fails too, and {', '.join(ids)} say it does not have the defect: its failure is "
                                         f"another one, or the record is wrong", []).append(where)
            if all(is_record_of(it, compiler) for it in notes):
                requests = all(is_request(it) for it in notes)
                if requests != (failure["cause"] == measurements.EDITION_UNCLAIMED):
                    found.setdefault(
                        f"the cause {failure['cause']} disagrees with {', '.join(ids)}: `{measurements.EDITION_UNCLAIMED}` goes with "
                        f"records of edition {FEATURE_EDITION} alone, and with every failure that shows no other",
                        []).append(where)
    return [f"{tests[0]}{f' and {len(tests) - 1} more' if len(tests) > 1 else ''}: {why}" for why, tests in found.items()]


# ── the list ─────────────────────────────────────────────────────────────────────────────────────────────────────────

def shown_by(measured: dict[str, dict[str, Any]], version: str | None = None) -> dict[str, list[str]]:
    """`{record id: the tests that show it}` on `version`, or on any version measured: each test once whatever the editions it
    fails at."""
    tests: dict[str, set[str]] = collections.defaultdict(set)
    for record in measured.values():
        for v, at in record["versions"].items():
            for _, test, failure in at["failures"] if version in (None, v) else ():
                for nid in failure.get("defects", ()):
                    tests[nid].add(test)
    return {nid: sorted(t) for nid, t in tests.items()}


def is_request(it: dict) -> bool:
    """Whether a record asks for a facility of an edition the project claims no mode for: a feature request, no defect."""
    return it.get("upstream_edition") == FEATURE_EDITION


def state_at(it: dict, version: str, record: dict[str, Any]) -> bool | None:
    """Whether `version` has the record's defect: what the record says of exactly that version, else what the version measured
    (a test that shows the defect fails there; every test that shows it on another version passes there), else what the record
    says of an older build of the same line (`has_defect_at`), else None, not known."""
    if version in (it.get(IN) or []):
        return True
    if version in (it.get(NOT_IN) or []):
        return False
    at = record["versions"].get(version)
    if at:
        shown = {(e, t) for v in record["versions"].values() for e, t, f in v["failures"] if it["id"] in f.get("defects", ())}
        here = {(e, t) for e, t, f in at["failures"] if it["id"] in f.get("defects", ())}
        if here and has_defect(it, version) is not False:
            return True
        if shown and shown <= at["passed"]:
            return False
    return has_defect_at(it, version)


def summary(items: list[dict], measured: dict[str, dict[str, Any]]) -> list[dict[str, Any]]:
    """One entry per project of the records: how many defects and feature requests are known,
    how many of each are unreported and how many no test shows, the same by status and class, and for each version measured, with
    the newest development revision a repro ran on, how many of the defects are there and how many of those are unreported, how
    many are gone or not known, and what its record still owes."""
    import measurements  # noqa: PLC0415  (loaded by `measured_failures`)

    shown = shown_by(measured)
    out = []
    for project in sorted({str(it.get("upstream_project")) for it in items}):
        records = [it for it in items if is_record_of(it, project.lower())]
        held = measured.get(project.lower(), {"version": None, "versions": {}})
        by: dict[tuple[str, str], collections.Counter] = collections.defaultdict(collections.Counter)
        for it in records:
            by[str(it.get("upstream_status")), str(it.get("upstream_class"))].update(
                {"records": 1, "without a test": it["id"] not in shown})
        development = max((v for it in records for v in it.get(IN) or [] if "-dev " in v and version_key(v)),
                          key=version_key, default=None)

        def counts(chosen: Iterable[dict]) -> dict[str, int]:
            chosen = list(chosen)
            return {"known": len(chosen), "unreported": sum(it.get("upstream_status") == "unreported" for it in chosen),
                    "without a test": sum(it["id"] not in shown for it in chosen)}

        versions = {}
        for v in dict.fromkeys([*held["versions"], *([development] if development else [])]):
            states = [(state_at(it, v, held), it) for it in records if not is_request(it)]
            at = held["versions"].get(v)
            versions[v] = {
                "there": sum(s is True for s, _ in states),
                "there and unreported": sum(s is True and it.get("upstream_status") == "unreported" for s, it in states),
                "gone": sum(s is False for s, _ in states), "not known": sum(s is None for s, _ in states),
                "tests": len(at["passed"]) + len(at["unlocated"]) + len(at["failures"]) if at else 0,
                "linked": sum(1 for _, _, f in at["failures"] if f.get("defects") and f["cause"] == measurements.NONCONFORMANCE) if at else 0,
                "requests linked": sum(1 for _, _, f in at["failures"] if f.get("defects") and f["cause"] == measurements.EDITION_UNCLAIMED) if at else 0,
                **{k: at[k] if at else {} for k in ("unclassified", "unlinked", "requests unlinked")},
                "incomplete": sorted(set(at["unlinked"]) - set(at["complete"]), key=int) if at else []}
        out.append({
            "project": project, "measured": held["version"],
            "defects": counts(it for it in records if not is_request(it)),
            "requests": counts(it for it in records if is_request(it)),
            "by_status_and_class": [{"status": s, "class": c, **n} for (s, c), n in sorted(by.items())],
            "versions": versions})
    return out


def has_defect_at(it: dict, version: str) -> bool | None:
    """What the record says of exactly the line `version` belongs to: `has_defect`, but a release says nothing of a development
    line that was not tried."""
    major_minor = version_key(version)[:2]
    named = [v for v in (it.get(IN) or []) + (it.get(NOT_IN) or []) if (k := version_key(v)) and k[:2] == major_minor
             and k <= version_key(version)]
    return has_defect(it, version) if named else None


def headline(s: dict[str, Any]) -> str:
    """The one line that answers "how many defects are known, how many are not reported"."""
    d, r = s["defects"], s["requests"]
    own = s["versions"].get(s["measured"], {"unlinked": {}, "unclassified": {}, "requests unlinked": {}})
    owed, requests = (sum(own["unlinked"].values()), sum(own["unclassified"].values())), sum(own["requests unlinked"].values())
    line = f"{s['project']}: {d['known']} defects and missing features known, {d['unreported']} of them not reported"
    line += f"; {r['known']} facilities new in COBOL {FEATURE_EDITION} known to be missing, {r['unreported']} not requested"
    if any(owed):
        line += f"; at least so many, since {owed[0]} measured nonconformances are linked to no record and {owed[1]} failures have no cause"
    if requests:
        line += f"; {requests} more failures show a facility the compiler has no mode for and are linked to no request"
    return line


def version_line(version: str, n: dict[str, Any]) -> str:
    """The one line that answers "how many of them are still there on this version, and how many of those are unreported"."""
    line = (f"{version}: {n['there']} of the defects are there, {n['there and unreported']} of those not reported; {n['gone']} are "
            f"gone, {n['not known']} not known")
    if not n["tests"]:
        return line + "; the suite was not measured on it"
    def by_edition(counts: dict[str, int]) -> str:
        return " · ".join(f"{e} {k}" for e, k in counts.items())

    line += (f"; {n['tests']} results, {n['linked']} nonconformances linked, unlinked {by_edition(n['unlinked'])}, unclassified "
             f"{by_edition(n['unclassified'])}; facilities of an edition it has no mode for: {n['requests linked']} failures linked, "
             f"unlinked {by_edition(n['requests unlinked'])}")
    if n["incomplete"]:
        line += f"; its first measurement is not complete at {', '.join(n['incomplete'])}, so its counts there may still rise"
    return line


def print_summary(summaries: list[dict[str, Any]]) -> None:
    for s in summaries:
        print(headline(s))
        for version, n in s["versions"].items():
            print(f"  {version_line(version, n)}")
        print(f"  {'status':15} {'class':28} {'records':>7} {'without a test':>14}")
        for row in s["by_status_and_class"]:
            print(f"  {row['status']:15} {row['class']:28} {row['records']:7} {row['without a test']:14}")


def title_of(it: dict) -> str:
    """The record's title without the id it opens with."""
    return re.sub(rf"\A{re.escape(str(it.get('id')))}\s*[—-]\s*", "", str(it.get("title", "")))


def print_list(items: list[dict], measured: dict[str, dict[str, Any]], as_json: bool, top: int | None) -> int:
    """Every record, by the state of its report, with the tests that show it, and the summary."""
    shown, summaries = shown_by(measured), summary(items, measured)
    rows = [{"id": it["id"], "title": title_of(it), "editions": it.get("editions"), **{k: it[k] for k in KEYS if k.startswith("upstream_") and k in it},
             "tests": shown.get(it["id"], [])}
            for it in sorted(items, key=lambda it: (str(it.get("upstream_status")), work.id_order(it["id"])))]
    if as_json:
        print(json.dumps({"records": rows, "summary": summaries}, ensure_ascii=False))
        return 0
    for r in rows[:top]:
        print(f"  {r['id']:8} {r['upstream_status']:14} {r['upstream_class']:27} {len(r['tests']):4} test(s)  {r['title'][:110]}".rstrip())
    print_summary(summaries)
    return 0


# ── the registers ────────────────────────────────────────────────────────────────────────────────────────────────────

#: The most citations a row of a register shows; the record has them all.
CITED = 3
_ROMAN = {"I": 1, "V": 5, "X": 10, "L": 50}


def edition_of(c: citation.Citation) -> int | None:
    """The edition a citation is of; an amendment's is the edition it amends."""
    return citation.SOURCE_EDITION.get(c.edition, c.edition)


def cited_rules(it: dict, edition: int) -> list[citation.Citation]:
    """The rules a record rests on, for the register of `edition`: those of the edition's own text that its expected result and
    its `## The rule in each edition` cite, else those of the edition the report claims, else those of the first text cited. A
    record whose expected result cites none is read whole."""
    sections = body_sections(it.get("_body", ""))
    texts = [section_named(sections, "Expected result") or "", section_named(sections, "The rule in each edition") or ""]
    found: list[citation.Citation] = []
    for text in ("\n".join(texts), it.get("_body", "")):
        found = found or [c for c in citation.scan(text) if c.error is None and c.edition is not None]
    for of in (edition, int(it["upstream_edition"]), *([edition_of(found[0])] if found else [])):
        if own := [c for c in found if edition_of(c) == of]:
            return list({citation.render(c): c for c in own}.values())
    return []


def _roman(token: str) -> int:
    values = [_ROMAN[ch] for ch in token]
    return sum(-v if any(w > v for w in values[i + 1:]) else v for i, v in enumerate(values))


def clause_order(c: citation.Citation, edition: int) -> tuple:
    """The order of a citation in the register of `edition`: the edition's own text first, then clause by clause in the text's
    order, the 1985 text's sections by the number their Roman numerals spell and an annex after the clauses."""
    of = edition_of(c)

    def part(token: str) -> tuple[int, int, str]:
        if token.isdigit():
            return 0, int(token), ""
        return (0, _roman(token), "") if of == 1985 and set(token) <= set(_ROMAN) else (1, 0, token)

    return of != edition, of, [part(t) for t in re.findall(r"\d+|[A-Z]+", c.locator)], [part(t) for t in re.findall(r"\d+|[A-Z]+", c.rule or "")]


def cell(text: str) -> str:
    """`text` as the cell of a Markdown table: the characters Markdown would read as markup escaped, outside a code span."""
    parts = re.split(r"(`[^`]*`)", " ".join(text.split()))
    return "".join(p.replace("|", r"\|") if n % 2 else re.sub(r"([\\|*_<\[\]`])", r"\\\1", p) for n, p in enumerate(parts))


def report_cell(it: dict) -> str:
    """The state of a record's report, with its ticket as a link."""
    said, ref = STATUSES[it["upstream_status"]], str(it.get("upstream_ref") or "")
    if m := re.search(r"/([a-z-]+)/(\d+)/?\Z", ref):
        return f"{said}: [{m[1]} {m[2]}]({ref})"
    return f"{said}: {cell(ref)}" if ref else said


def table(head: Iterable[str], rows: Iterable[Iterable[Any]]) -> list[str]:
    head = list(head)
    return ["| " + " | ".join(head) + " |", "|" + " --- |" * len(head), *("| " + " | ".join(map(str, r)) + " |" for r in rows), ""]


def group_of(it: dict) -> str:
    """The heading a record stands under in a register."""
    return REQUESTS if is_request(it) else CLASSES[it["upstream_class"]]


def render(edition: int, items: list[dict]) -> str:
    """The register of `edition`: its totals, the versions, and every record that names the edition, by what the fault does and
    then by clause."""
    held = [it for it in items if str(edition) in it["editions"]]
    rules = {it["id"]: cited_rules(it, edition) for it in held}
    held.sort(key=lambda it: ([clause_order(c, edition) for c in rules[it["id"]][:1]], work.id_order(it["id"])))
    groups = {g: at for g in (*CLASSES.values(), REQUESTS) if (at := [it for it in held if group_of(it) == g])}
    states = [s for s in STATUSES if any(it["upstream_status"] == s for it in held)]
    versions = sorted({v for it in held for v in (*it[IN], *it[NOT_IN])}, key=version_key)

    def by_state(at: list[dict]) -> list[int]:
        return [*(sum(it["upstream_status"] == s for it in at) for s in states), len(at)]

    out = [f"# GnuCOBOL's faults against COBOL {edition}", "",
           f"Every known fault of GnuCOBOL that breaks a rule of COBOL {edition}, from the [records](records/). A record holds the smallest "
           "program that shows the fault, the command, the observed and the expected result, and the text of a report.",
           "`python scripts/spec/gnucobol_register.py --write` writes this file from the records, so a change belongs in a record.", "",
           f"A rule is of the {edition} text where the record cites it, and otherwise of the edition its citation names. A version "
           "named neither with nor without the fault was not tried.", "",
           "## Totals", "",
           *table(["Fault", *(STATUSES[s] for s in states), "all"],
                  [*([g, *by_state(at)] for g, at in groups.items()), ["All", *by_state(held)]]),
           *table(["Version", "with the fault", "without it", "not tried"],
                  [[v, n := sum(v in it[IN] for it in held), m := sum(v in it[NOT_IN] for it in held), len(held) - n - m] for v in versions])]
    for g, at in groups.items():
        out += [f"## {g}", "", *table(
            ["Record", "Rule", "Fault", "With the fault", "Without it", "Report"],
            [[f"[{it['id']}](records/{it['id']}.md)",
              ", ".join(citation.render(c) for c in rules[it["id"]][:CITED]) + (" and others" if len(rules[it["id"]]) > CITED else ""),
              cell(title_of(it)), ", ".join(it[IN]), ", ".join(it[NOT_IN]), report_cell(it)] for it in at])]
    return "\n".join(out).rstrip("\n") + "\n"


def write(records: pathlib.Path = RECORDS) -> list[str]:
    """Write the registers beside `records`; the names of those that changed."""
    items, changed = work.load(records), []
    for edition in work.EDITIONS:
        path, text = records.parent / f"{edition}.md", render(edition, items)
        if not path.is_file() or path.read_bytes() != text.encode("utf-8"):
            path.write_text(text, encoding="utf-8", newline="\n")
            changed.append(path.name)
    return changed


def problems(records: pathlib.Path = RECORDS) -> tuple[list[dict], list[str]]:
    """`(the records, everything wrong with them and with the registers)`: the unreadable files, each record's own problems and,
    when every record is sound, the registers. For the repository's own records also the ids the work register holds too and
    the links of the measurements."""
    items, bad = work.read_notes(records)
    for it in items:
        bad += record_problems(it)
    if not items:
        bad.append(f"{records} holds no record")
    if not bad:
        for edition in work.EDITIONS:
            path = records.parent / f"{edition}.md"
            if not path.is_file() or path.read_bytes().decode("utf-8") != render(edition, items):
                bad.append(f"{path.name} is not what the records give: run `python scripts/spec/gnucobol_register.py --write`")
    if records.resolve() == RECORDS.resolve():
        bad += work.shared_id_problems()
        measured, unread = measured_failures()
        bad += unread + (link_problems(items, measured) if measured else [])
    return items, bad


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    what = ap.add_mutually_exclusive_group(required=True)
    what.add_argument("--check", action="store_true", help="refuse a record below the bar, a link that does not hold and a stale register")
    what.add_argument("--write", action="store_true", help="write the registers from the records")
    what.add_argument("--list", action="store_true", help="each record with the tests that show it, and the summary")
    ap.add_argument("--json", action="store_true", help="--list: one JSON object")
    ap.add_argument("--top", type=int, help="--list: only the first N records")
    a = ap.parse_args(argv)
    if a.write:
        changed = write()
        print(f"{TOOL}WRITTEN — {', '.join(changed) or 'nothing changed'} ===")
        return 0
    if a.list:
        measured, unread = measured_failures()
        if unread:
            raise SystemExit("\n".join(unread))
        return print_list(work.load(RECORDS), measured, a.json, a.top)
    items, bad = problems()
    for line in bad[:40]:
        print(f"  {line}")
    print(f"{TOOL}{f'RED — {len(bad)} problem(s)' if bad else 'GREEN'} — {len(items)} record(s); " + ", ".join(
        f"{y}: {sum(str(y) in (it.get('editions') or ()) for it in items)}" for y in work.EDITIONS) + " ===")
    return 1 if bad else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
