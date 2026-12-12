#!/usr/bin/env python3
"""The facility resolver on planted registers (DESIGN-conformance-suite.md section 3.5, kb/Work PB4689): the three forms, a
window as a set of editions, the proposal of a row's facility and what holds it to its window."""
import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # scripts/spec/facility.py

EDITIONS = ["85", "2002", "2014", "2023"]


def _registers():
    """A tree holding two constructs, a function table and a reserved-word list with a word that is reserved, released and
    reserved again."""
    root = scratch_dir("facility-")
    vm = root / "tests" / "version-matrix"
    (vm / "constructs").mkdir(parents=True)
    for cid, intro, removed in (("aligned-clause-2002", 2002, None), ("alter-removed-2002", 85, 2002),
                                ("never-2014", 2014, 2014)):
        row = {"id": cid, "introducedIn": intro, "removedIn": removed}
        (vm / "constructs" / f"{cid}.json").write_text(json.dumps(row), encoding="utf-8", newline="\n")
    (vm / "intrinsic-introductions.json").write_text(json.dumps({"editions": [
        {"edition": 85, "functions": ["ACOS"]}, {"edition": 2014, "functions": ["ABS"]}]}), encoding="utf-8", newline="\n")
    (vm / "reserved-words.json").write_text(json.dumps({"words": [
        {"word": "SCREEN", "r85": False, "r2002": True, "r2014": True, "r2023": True},
        {"word": "GAPPY", "r85": True, "r2002": True, "r2014": False, "r2023": True},
        {"word": "UNRESERVED", "r85": False, "r2002": False, "r2014": False, "r2023": False}]}), encoding="utf-8", newline="\n")
    return T.Registry.from_repository(EDITIONS, root)


def case_00_a_facility_has_one_of_three_forms(expect):
    for text, parsed in (("construct:aligned-clause-2002", ("construct", "aligned-clause-2002")),
                         ("function:CURRENT-DATE", ("function", "CURRENT-DATE")), ("word:SCREEN", ("word", "SCREEN"))):
        expect.equal(f"{text} parses", T.parse(text), parsed)
    for text in ("aligned-clause", "construct:Aligned", "function:abs", "word:", "label:X", "construct:a--b"):
        try:
            T.parse(text)
            expect(f"{text!r} is refused", False, "no error")
        except T.FacilityError:
            expect(f"{text!r} is refused", True)


def case_01_a_window_is_a_set_of_editions_read_from_its_register(expect):
    reg = _registers()
    expect.equal("a construct from its introduction", reg.window("construct:aligned-clause-2002").editions, ("2002", "2014", "2023"))
    expect.equal("a construct to the edition before its removal", reg.window("construct:alter-removed-2002").editions, ("85",))
    expect.equal("a construct introduced and removed at one edition exists at none, and keeps its introduction",
                 (reg.window("construct:never-2014").editions, reg.window("construct:never-2014").introduced), ((), 2014))
    expect.equal("a function from the edition its table lists it under", reg.window("function:ABS").editions, ("2014", "2023"))
    expect.equal("a function of the first edition", reg.window("function:ACOS").editions, tuple(EDITIONS))
    expect.equal("a word reserved, released and reserved again has no 2014 in its window",
                 reg.window("word:GAPPY").editions, ("85", "2002", "2023"))
    expect("a word reserved nowhere is no facility", "word:UNRESERVED" not in reg)
    try:
        reg.window("function:NOSUCH")
        expect("a facility no register holds is refused", False, "no error")
    except T.FacilityError as e:
        expect("a facility no register holds is refused, naming the register", "intrinsic-introductions.json" in str(e), str(e))


def case_02_a_band_is_inside_a_window_or_names_what_is_outside(expect):
    reg = _registers()
    window = reg.window("function:ABS")
    expect.equal("a band inside", T.contained(["2014", "2023"], window), [])
    expect.equal("the editions of a band the window lacks", T.contained(["2002", "2014"], window), ["2002"])
    split = lambda value: value.split(",")  # noqa: E731
    rows = {"AR-1": {"editions": "2002,2014,2023", "facility": "function:ABS"},
            "AR-2": {"editions": "2014,2023", "facility": "function:ABS"},
            "AR-3": {"editions": "2014,2023", "facility": "function:NOSUCH"},
            "AR-4": {"editions": "85,2002", "facility": ""}}
    found = T.problems(rows, reg, split)
    expect("a row outside its window and a row naming nothing are the two problems",
           len(found) == 2 and found[0].startswith("AR-1: exists at 2002") and found[1].startswith("AR-3:"), str(found))
    later = lambda band, fac: T.later_start({"editions": band, "facility": fac}, reg, split)  # noqa: E731
    expect.equal("a band that starts after its window records its own edge", later("2023", "function:ABS"), True)
    expect.equal("a band that starts with its window does not", later("2014,2023", "function:ABS"), False)
    expect.equal("a row with no facility does not", later("2023", ""), False)
    expect.equal("starts_after reads the oldest edition", (T.starts_after(["85", "2002"], "85"), T.starts_after(["2002"], "85")),
                 (False, True))


def case_03_the_proposal_takes_the_first_step_that_answers(expect):
    reg = _registers()
    rule = lambda rid, section, subject: {"id": rid, "section": section, "subject": subject}  # noqa: E731
    decisions = {"14.9": {"facility": "construct:aligned-clause-2002", "why": "w"},
                 "14.9.17": {"facility": "none", "why": "w"},
                 "SR-14.9.1.3-1": {"facility": "function:ABS", "why": "w"}}
    seeder = T.Seeder(reg, decisions)
    expect.equal("a clause's decision covers its subclauses", seeder.candidate(rule("GR-1", "14.9.3.4", "x")),
                 ("construct:aligned-clause-2002", True))
    expect.equal("the nearer clause decides", seeder.candidate(rule("GR-2", "14.9.17.3", "x")), (None, True))
    expect.equal("a rule id decides over its clause", seeder.candidate(rule("SR-14.9.1.3-1", "14.9.1.3", "x")),
                 ("function:ABS", True))
    seeder = T.Seeder(reg, {})
    expect.equal("a clause 15 rule is of the function its subject names", seeder.candidate(rule("AR-1", "15.7.3", "ABS function")),
                 ("function:ABS", True))
    expect.equal("a function the table lacks answers nothing", seeder.candidate(rule("AR-2", "15.8.3", "NOSUCH function")),
                 (None, False))
    expect.equal("a subject that is one construct's name answers, unfirmly",
                 seeder.candidate(rule("SR-1", "13.18.1.3", "ALIGNED clause")), ("construct:aligned-clause-2002", False))
    expect.equal("a construct with its removal suffix answers by its base", seeder.candidate(rule("SR-2", "14.9.17.3", "ALTER")),
                 ("construct:alter-removed-2002", False))
    expect.equal("a subject no construct is named for answers nothing", seeder.candidate(rule("SR-3", "9.9", "Files")), (None, False))


def case_04_a_proposal_whose_band_leaves_the_window_is_a_finding(expect):
    reg = _registers()
    seeder = T.Seeder(reg, {"7.3": {"facility": "construct:aligned-clause-2002", "why": "w"}})
    row = {"id": "GR-7.3-1", "section": "7.3.1", "subject": "x"}
    inside = seeder.propose(row, ["2002", "2023"])
    expect.equal("a band inside the window is proposed", (inside.facility, inside.finding), ("construct:aligned-clause-2002", None))
    outside = seeder.propose(row, ["85", "2002"])
    expect("a band outside is not proposed; a decision's finding is firm",
           outside.facility is None and outside.firm and "exists at 85" in (outside.finding or ""), str(outside))
    guess = T.Seeder(reg, {}).propose({"id": "SR-1", "section": "13.18.1.3", "subject": "ALIGNED clause"}, ["85", "2002"])
    expect("a construct named by the subject alone is only a finding, not firm", guess.facility is None and guess.finding and not guess.firm,
           str(guess))
    expect("a rule no step answers has no proposal and no finding",
           T.Seeder(reg, {}).propose({"id": "SR-9", "section": "9.9", "subject": "Files"}, ["2002"]) == T.Proposal(None))


def case_05_the_decisions_file_is_checked(expect):
    path = scratch_dir("facility-decisions-") / "decisions.json"

    def read(entries):
        path.write_text(json.dumps({"decisions": entries}), encoding="utf-8", newline="\n")
        return T.decisions_of(path)

    expect.equal("a clause, a rule id and `none`", read({"14.9": {"facility": "construct:a-2002", "why": "w"},
                                                       "FMT-8.4.3.11.2": {"facility": "none", "why": "w"},
                                                       "GR-1.1.1-4": {"facility": "word:SCREEN", "why": "w"}}).keys(),
                 {"14.9": 0, "FMT-8.4.3.11.2": 0, "GR-1.1.1-4": 0}.keys())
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
