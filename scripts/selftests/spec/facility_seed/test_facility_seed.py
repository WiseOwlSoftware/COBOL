#!/usr/bin/env python3
"""The seed of a row's facility on planted registers (DESIGN-conformance-suite.md section 3.5): the first step that answers, what a
proposal does with a band outside the window, and the decisions file's checks."""
import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # scripts/spec/facility_seed.py

EDITIONS = ["85", "2002", "2014", "2023"]


def _registry():
    """A tree holding the constructs, the function table and the (empty) reserved words the cases read."""
    root = scratch_dir("facility-seed-")
    vm = root / "tests" / "version-matrix"
    (vm / "constructs").mkdir(parents=True)
    for cid, intro, removed in (("aligned-clause-2002", 2002, None), ("alter-removed-2002", 85, 2002)):
        row = {"id": cid, "introducedIn": intro, "removedIn": removed}
        (vm / "constructs" / f"{cid}.json").write_text(json.dumps(row), encoding="utf-8", newline="\n")
    (vm / "intrinsic-introductions.json").write_text(json.dumps({"editions": [
        {"edition": 85, "functions": ["ACOS"]}, {"edition": 2014, "functions": ["ABS"]}]}), encoding="utf-8", newline="\n")
    (vm / "reserved-words.json").write_text(json.dumps({"words": []}), encoding="utf-8", newline="\n")
    return T.Registry.from_repository(EDITIONS, root)


def _rule(rid, section, subject):
    return {"id": rid, "section": section, "subject": subject}


def case_00_the_proposal_takes_the_first_step_that_answers(expect):
    reg = _registry()
    decisions = {"14.9": {"facility": "construct:aligned-clause-2002", "why": "w"},
                 "14.9.17": {"facility": "none", "why": "w"},
                 "SR-14.9.1.3-1": {"facility": "function:ABS", "why": "w"}}
    seeder = T.Seeder(reg, decisions)
    expect.equal("a clause's decision covers its subclauses", seeder.candidate(_rule("GR-1", "14.9.3.4", "x")),
                 ("construct:aligned-clause-2002", True))
    expect.equal("the nearer clause decides", seeder.candidate(_rule("GR-2", "14.9.17.3", "x")), (None, True))
    expect.equal("a rule id decides over its clause", seeder.candidate(_rule("SR-14.9.1.3-1", "14.9.1.3", "x")),
                 ("function:ABS", True))
    seeder = T.Seeder(reg, {})
    expect.equal("a clause 15 rule is of the function its subject names",
                 seeder.candidate(_rule("AR-1", "15.7.3", "ABS function")), ("function:ABS", True))
    expect.equal("a function the table lacks answers nothing",
                 seeder.candidate(_rule("AR-2", "15.8.3", "NOSUCH function")), (None, False))
    expect.equal("a subject that is one construct's name answers, unfirmly",
                 seeder.candidate(_rule("SR-1", "13.18.1.3", "ALIGNED clause")), ("construct:aligned-clause-2002", False))
    expect.equal("a construct with its removal suffix answers by its base",
                 seeder.candidate(_rule("SR-2", "14.9.17.3", "ALTER")), ("construct:alter-removed-2002", False))
    expect.equal("a subject no construct is named for answers nothing",
                 seeder.candidate(_rule("SR-3", "9.9", "Files")), (None, False))


def case_01_a_proposal_whose_band_leaves_the_window_is_a_finding(expect):
    reg = _registry()
    seeder = T.Seeder(reg, {"7.3": {"facility": "construct:aligned-clause-2002", "why": "w"}})
    row = _rule("GR-7.3-1", "7.3.1", "x")
    inside = seeder.propose(row, ["2002", "2023"])
    expect.equal("a band inside the window is proposed", (inside.facility, inside.finding),
                 ("construct:aligned-clause-2002", None))
    outside = seeder.propose(row, ["85", "2002"])
    expect("a band outside is not proposed; a decision's finding is firm",
           outside.facility is None and outside.firm and "exists at 85" in (outside.finding or ""), str(outside))
    guess = T.Seeder(reg, {}).propose(_rule("SR-1", "13.18.1.3", "ALIGNED clause"), ["85", "2002"])
    expect("a construct named by the subject alone is only a finding, not firm",
           guess.facility is None and bool(guess.finding) and not guess.firm, str(guess))
    expect("a rule no step answers has no proposal and no finding",
           T.Seeder(reg, {}).propose(_rule("SR-9", "9.9", "Files"), ["2002"]) == T.Proposal(None))


def case_02_the_decisions_file_is_checked(expect):
    path = scratch_dir("facility-decisions-") / "decisions.json"

    def read(entries):
        path.write_text(json.dumps({"decisions": entries}), encoding="utf-8", newline="\n")
        return T.decisions_of(path)

    got = read({"14.9": {"facility": "construct:a-2002", "why": "w"}, "FMT-8.4.3.11.2": {"facility": "none", "why": "w"},
                "GR-1.1.1-4": {"facility": "word:SCREEN", "why": "w"}})
    expect.equal("a clause, a rule id without an ordinal, a rule id and `none` are read",
                 sorted(got), ["14.9", "FMT-8.4.3.11.2", "GR-1.1.1-4"])
    for name, entries in (("a key that is neither a clause nor a rule id", {"the end": {"facility": "none", "why": "w"}}),
                          ("no why", {"14.9": {"facility": "construct:a-2002"}}),
                          ("a facility of no form", {"14.9": {"facility": "aligned", "why": "w"}}),
                          ("a key the entry does not use", {"14.9": {"facility": "none", "why": "w", "x": "y"}})):
        try:
            read(entries)
            expect(f"{name} is refused", False, "no error")
        except ValueError:
            expect(f"{name} is refused", True)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
