#!/usr/bin/env python3
# SELF-TEST-CLOCK: real — a report file's modification time (the real clock) is compared with the ledger entry's dispatch time
"""Cases of dispatch_ledger's in-flight overlap refusal and stale pruning (kb/Work PB6357 item 2): a group that shares a
note or a MEMBER with another dispatch still running is refused, and one that shares only a FILE is not (kb/Work PB4452,
PB6517: git merges independent edits to one file); a dispatch a report answered is finished work (the group continues it),
a terminal note is no overlap, a group of the same wave is its own re-render, and an entry older than 7 days is pruned (and
holds nothing). Plus inflight.hold, the planner's matching rule, and the absence of any file-level hold.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/dispatch_ledger/test_overlap.py"""
from __future__ import annotations

import json
import sys
import time

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

dl = selftest_cases.subject(__file__)   # scripts/orchestrator/dispatch_ledger.py
import coord  # noqa: E402
import inflight  # noqa: E402
import reports  # noqa: E402

NOW = time.time()
LIVE = lambda i: False   # noqa: E731  (no note is terminal)


def _ledger(entries: list[dict]):
    d = scratch_dir("ledger-overlap-")
    (d / coord.DISPATCH_LEDGER).write_text(json.dumps({"groups": entries}), encoding="utf-8", newline="\n")
    return d


def _entry(wave: str, letter: str, notes: list[str], files: list[str], at: float = NOW,
           members: dict | None = None) -> dict:
    return {"wave": wave, "letter": letter, "slug": f"w{wave}{letter}", "notes": notes, "files": files,
            "members": members or {}, "at": at}


def case_010_a_shared_note_or_member_with_a_running_dispatch_is_refused_a_shared_file_is_not(expect):
    d = _ledger([_entry("5", "a", ["PB1"], ["src/A.cs", "src/B.cs", "Directory.Build.props"],
                        members={"src/A.cs": ["A.Run"], "src/B.cs": ["B.Bind"]})])
    ask = lambda g, **kw: dl.in_flight_overlaps(d, "6", [g], [], kw.get("terminal", LIVE))   # noqa: E731
    expect.equal("a group on ANOTHER MEMBER of a running dispatch's file renders: git merges the two (PB4452, PB6517)",
                 ask({"letter": "A", "notes": ["PB9"], "files": ["src/B.cs"], "members": {"src/B.cs": ["B.Sync"]}}), [])
    expect.equal("a group on a file either side claims WHOLE renders (the ABI pin every bump edits, PB6517's 113 holds)",
                 (ask({"letter": "A", "notes": ["PB9"], "files": ["Directory.Build.props"]}),
                  ask({"letter": "A", "notes": ["PB9"], "files": ["src/B.cs"]})), ([], []))
    why = ask({"letter": "A", "notes": ["PB9"], "files": ["src/B.cs"], "members": {"src/B.cs": ["B.Bind"]}})
    expect.equal("a group on the SAME MEMBER is refused, and the refusal names the group, the member, the dispatch and the "
                 "way out", (len(why), bool(why) and all(s in why[0] for s in ("group A", "src/B.cs#B.Bind", "w5a", "--release"))),
                 (1, True))
    expect.equal("a shared NOTE is refused", len(ask({"letter": "A", "notes": ["PB1", "PB9"], "files": ["src/Z.cs"]})), 1)
    expect.equal("a disjoint group passes", ask({"letter": "A", "notes": ["PB9"], "files": ["src/Z.cs"]}), [])
    expect.equal("a terminal note is no overlap", ask({"letter": "A", "notes": ["PB1"], "files": ["src/Z.cs"]}, terminal=lambda i: i == "PB1"), [])
    expect.equal("a backslash path is the same file",
                 len(ask({"letter": "A", "notes": ["PB9"], "files": ["src\\A.cs"], "members": {"src\\A.cs": ["A.Run"]}})), 1)


def case_020_the_same_wave_and_an_answered_dispatch_are_no_overlap(expect):
    d = _ledger([_entry("5", "a", ["PB1"], ["src/A.cs"], at=time.time() - 3600)])   # dispatched an hour ago: its report is newer
    expect.equal("a group of the SAME wave is its own re-render (or its member-split sibling), never an overlap",
                 dl.in_flight_overlaps(d, "5", [{"letter": "A", "notes": ["PB1"], "files": ["src/A.cs"]}], [], LIVE), [])
    rd = scratch_dir("ledger-overlap-reports-")
    rp = rd / "w5a-PB1-report.md"
    rp.write_text("DONE\n# x\n**Status:** DONE · **branch:** `b` · **HEAD:** `1234567`\n", encoding="utf-8", newline="\n")
    rep = reports.parse_report(rp)
    got = dl.in_flight_overlaps(d, "6", [{"letter": "A", "notes": ["PB9"], "files": ["src/A.cs"]}], [rep], LIVE)
    expect.equal("a dispatch its report answered is FINISHED work the new group continues (the planner joins it), no overlap", got, [])


def case_030_an_entry_older_than_seven_days_is_stale_pruned_and_holds_nothing(expect):
    d = _ledger([_entry("5", "a", ["PB1"], ["src/A.cs"], at=NOW - 8 * 86400), _entry("6", "a", ["PB2"], ["src/B.cs"], at=NOW - 6 * 86400),
                 {"wave": "7", "letter": "a", "notes": ["PB3"], "files": []}])
    gone = dl.prune_stale(d, NOW)
    expect.equal("8 days old and one with no time are stale and pruned; 6 days old stays",
                 sorted(g["slug"] if "slug" in g else "w7a" for g in gone), ["w5a", "w7a"])
    expect.equal("the ledger keeps what is not stale", [g["slug"] for g in coord.ledger_groups(d)], ["w6a"])
    expect.equal("a second prune finds nothing and writes nothing", dl.prune_stale(d, NOW), [])


def case_040_only_a_shared_member_holds_and_no_file_level_hold_exists(expect):
    C = inflight.Claim.of
    a, b, c = C({"x.cs"}, {"x.cs": ["T.M"]}), C({"x.cs"}, {"x.cs": ["T.N"]}), C({"x.cs"}, {"x.cs": ["T.M"]})
    expect.equal("hold: another member of one file is no hold, a whole-file claim is no hold, the same member holds",
                 (inflight.hold(a, b), inflight.hold(a, C({"x.cs"})), inflight.hold(a, c)), (None, None, "x.cs#T.M"))
    md, md2 = C({"docs/X.md"}, {"docs/X.md": ["Table 7"]}), C({"docs/X.md"}, {"docs/X.md": ["Table 7"]})
    expect.equal("hold: one Markdown section (a whole table or chapter) is PROSE and holds nothing; the code member still does",
                 (inflight.hold(md, md2), inflight.hold(md | a, md2 | c)), (None, "x.cs#T.M"))
    expect.equal("no file-level hold exists to come back (PB6517 deleted inflight.file_hold, which PB6357 item 2 had added)",
                 hasattr(inflight, "file_hold"), False)


def case_050_the_hold_text_says_member(expect):
    expect.equal("the planner's hold text names a member", dl.COLLISION_WAIT, "same-member collision with in-flight work ")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
