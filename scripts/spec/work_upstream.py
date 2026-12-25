#!/usr/bin/env python3
"""THE UPSTREAM RECORDS AND THE FAILURES THAT SHOW THEM: what the conformance suite's record of a second compiler says of
each `kind: upstream` note, and what each note says of the compiler's versions.

    python scripts/spec/work.py upstream [--json] [--top N]    # each record with the tests that show it, and the summary
    python scripts/spec/work.py check                          # the checks below, with the register's others

THE LINK is written in one place, the failing test's measurement (`defects`, conformance-suite/harness/measurements.py,
DESIGN-conformance-suite.md section 5); a note lists no test, and this module counts them. `link_problems` refuses a link that
names no note, a note that is no record of that compiler's defects, a withdrawn one, one whose own text says the measured version
does not have the defect, and a cause that disagrees with the record's edition.

WHAT IS NO NONCONFORMANCE IS COUNTED APART. A failure of the cause `gnucobol-edition-unclaimed` shows a facility new in an
edition the project claims no mode for: a feature request. The summary counts such failures, linked and not, beside the
nonconformances and never among them, as it counts their records (`is_request`).

THE VERSIONS. `upstream_in` lists the versions a run showed the defect in, `upstream_not_in` those a run (or the project's own
fix) showed without it; a version in neither was not tried. A version is a release (`3.2.0`) or a development revision
(`3.3-dev r5751`), so the two lists answer "is it in the release", "is it still in the development line" and "since when is it
gone", and a version measured later is one more entry.
"""
from __future__ import annotations

import collections
import pathlib
import re
import sys
from typing import Any, Iterable

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import work  # noqa: E402  (THE reader of the register; it imports this module inside its functions)

SUITE = work.REPO / "conformance-suite"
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
    """What is wrong with a record's `upstream_in` and `upstream_not_in`, as sentences that follow "upstream record": the lists,
    their spellings, a version in both, the version the repro ran on missing from the first, and a fix that names no version."""
    if it.get("upstream_status") == "withdrawn" and IN not in it and NOT_IN not in it:
        return []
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
    return bool(it) and it.get("kind") == "upstream" and str(it.get("upstream_project", "")).lower() == compiler


def link_problems(items: list[dict], measured: dict[str, dict[str, Any]]) -> list[str]:
    """Every link that does not hold: one line per note and reason, naming the first test and how many show it, so a renamed or
    withdrawn note is one problem and not one per test. A failure that several versions show is one judgement: each of its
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
                    why = f"{nid} is no note of kb/Work"
                elif not is_record_of(it, compiler):
                    why = f"{nid} is no `kind: upstream` record of {compiler}"
                elif it.get("upstream_status") == "withdrawn":
                    why = f"{nid} is withdrawn: it is no defect of {compiler}, or another record holds it"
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
                        f"records of edition {work.UPSTREAM_FEATURE_EDITION} alone, and with every failure that shows no other",
                        []).append(where)
    return [f"{tests[0]}{f' and {len(tests) - 1} more' if len(tests) > 1 else ''}: {why}" for why, tests in found.items()]


def live_problems(items: list[dict]) -> list[str]:
    """`work.py check`'s half of the link: the register's own problems with the committed measurements."""
    measured, bad = measured_failures()
    return bad + (link_problems(items, measured) if measured else [])


# ── the view ─────────────────────────────────────────────────────────────────────────────────────────────────────────

def shown_by(measured: dict[str, dict[str, Any]], version: str | None = None) -> dict[str, list[str]]:
    """`{note id: the tests that show it}` on `version`, or on any version measured: each test once whatever the editions it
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
    return it.get("upstream_edition") == work.UPSTREAM_FEATURE_EDITION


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
    """One entry per project of the records: how many defects and feature requests are known (every record but a withdrawn one),
    how many of each are unreported and how many no test shows, the same by status and class, and for each version measured, with
    the newest development revision a repro ran on, how many of the defects are there and how many of those are unreported, how
    many are gone or not known, and what its record still owes."""
    import measurements  # noqa: PLC0415  (loaded by `measured_failures`)

    shown = shown_by(measured)
    out = []
    for project in sorted({str(it.get("upstream_project")) for it in items if it.get("kind") == "upstream"}):
        records = [it for it in items if is_record_of(it, project.lower()) and it.get("upstream_status") != "withdrawn"]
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
    line += f"; {r['known']} facilities new in COBOL {work.UPSTREAM_FEATURE_EDITION} known to be missing, {r['unreported']} not requested"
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
