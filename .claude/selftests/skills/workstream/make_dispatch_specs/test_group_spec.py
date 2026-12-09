#!/usr/bin/env python3
# SELF-TEST-CLOCK: real — a report file's modification time (the real clock) is compared with the ledger entry's dispatch time
"""Cases of make_dispatch_specs.py and the implementer spec template (kb/Work PB6357 items 1, 2 and 4): the spec carries only the
group's own content (its notes, report path, scratch, codes, an orientation `orient.py` computed) and no whole-population
gate step, the standing rules live once in the agent definition, a group whose notes or files are in flight is refused, a
stale ledger entry is pruned, and the orientation is deduplicated, capped and fails loudly.
Run: python scripts/self_tests.py --only .claude/selftests/skills/workstream/make_dispatch_specs/test_group_spec.py"""
from __future__ import annotations

import json
import re
import sys
import time

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

mds = selftest_cases.subject(__file__)   # .claude/skills/workstream/make_dispatch_specs.py
import check_practices  # noqa: E402
import coord  # noqa: E402
import once_rule  # noqa: E402

CFG = {"wave": "9", "base": "abc", "scratch": "E:\\scratch\\fleet9", "stop_file": "E:\\scratch\\fleet9\\STOP-w9",
       "account": "operator"}
G = {"letter": "A", "slug": "w9a", "group": "G", "notes": "PB1, PB2", "lead": "PB1", "codes": "COBOL1", "root": "src/A.cs",
     "files": "`kb/Work/PB1.md`", "body": "NOTES: x"}


def case_010_the_template_is_the_groups_own_and_runs_no_whole_population_gate(expect):
    tpl = (mds.TEMPLATE).read_text(encoding="utf-8")
    agent = (mds.REPO / ".claude" / "agents" / "cobol-implementer.md").read_text(encoding="utf-8")
    expect.equal("the template has no whole-population gate step, and neither has the agent definition (the gate is a train's)",
                 (check_practices.NO_IMPLEMENTER_GATE.search(tpl), check_practices.NO_IMPLEMENTER_GATE.search(agent)), (None, None))
    expect.equal("the template tells the implementer to report READY and that the gate is a train's",
                 all(s in tpl for s in ("THE GATE IS A TRAIN'S, NOT YOURS", "report `READY`", "{orient}")), True)
    expect.equal("the standing rules are in the agent definition (re-probe, sibling sweep, checkpoint, goldens, register, DEVLOG, "
                 "self-review, the targeted tests) and are NOT repeated in the template",
                 (all(s in agent for s in ("RE-PROBE FIRST", "SIBLING SWEEP", "git grep --cached", "closes_rows", "pending-<slug>.md",
                                           "TARGETED TESTS AND CHEAP AUDITS", "READ THE SKILLS YOUR GROUP NEEDS")),
                  any(s in tpl for s in ("RE-PROBE FIRST", "SIBLING SWEEP", "git grep --cached", "closes_rows", "SELF-REVIEW"))),
                 (True, False))
    expect.equal("the rendered spec of a group is far smaller than the 129-line template it replaces (the owner's measure: "
                 "the spec is re-read through the run)", len(mds.render(CFG, G, ["src/A.cs"]).splitlines()) < 45, True)


def case_020_the_skill_reads_are_conditional_on_what_the_group_changes(expect):
    agent = (mds.REPO / ".claude" / "agents" / "cobol-implementer.md").read_text(encoding="utf-8")
    step = agent.split("2. READ THE SKILLS YOUR GROUP NEEDS", 1)[1].split("\n3. ", 1)[0]
    expect.equal("each public skill is read WHEN the group needs it, never every dispatch",
                 [bool(re.search(rf"{skill}.*?\bwhen\b|\bwhen\b.*?{skill}", step, re.S)) for skill in
                  ("engineering-standards", "dotnet-engineering", "spec-oracle", "variant-analysis")], [True] * 4)
    sr = agent.split("11. SELF-REVIEW", 1)[1].split("\n12. ", 1)[0]
    expect.equal("each self-review agent is applied when the diff warrants it",
                 all(f"`{x}.md` when" in sr for x in ("pr-test-analyzer", "silent-failure-hunter", "comment-analyzer", "type-design-analyzer")),
                 True)


def case_030_the_orientation_is_embedded_deduplicated_capped_and_fails_loudly(expect):
    d = mds.REPO
    present = "scripts/orchestrator/plan_wave.py"
    calls = []

    def run(argv):
        calls.append(argv)
        return 0, ("== a.py\n" + "   PB1: learned the same long sentence about the planner that two notes both carry, word for word.\n" * 2
                   + "   PB2: learned the same long sentence about the planner that two notes both carry, word for word.\n"
                   + "   PB3: a distinct long sentence about the survey that only one note carries here, entirely its own.\n")
    text = mds.orient_text([present, "src/NoSuchFile.cs"], run=run)
    expect.equal("orient.py runs ONCE over the files that exist, and only those",
                 (len(calls), calls[0][-1:], "NoSuchFile" in " ".join(calls[0])), (1, [present], False))
    expect.equal("a sentence a later line repeats is dropped (the once rule), a distinct one stays",
                 (once_rule.repeated_sentences(text), "survey that only one note carries" in text, text.count("planner that two notes")), ([], True, 1))
    # PB6405: two files list the same two consecutive commits; each line is cut short of a stop, so the check's sentence
    # runs from the end of the first line into the second, and no line alone repeats a counted sentence.
    hist = ("-- HISTORY\n   02f7da79e5 2026-11-23 WIP checkpoint: PB2627 the catalog row names no member; the renderer keys on the function\n"
            "   d514b2f39f 2026-11-21 PB4976: the audit reads the abbreviation\n")
    joined = mds.orient_text([present], run=lambda argv: (0, "== a.cs\n" + hist + "== b.cs\n" + hist + "   9e4c53ec08 2026-11-21 a third commit\n"))
    expect.equal("a sentence repeated across a line break is dropped too (the check's reading), the distinct line stays",
                 (once_rule.repeated_sentences(joined), "9e4c53ec08" in joined), ([], True))
    big = mds.orient_text([present], run=lambda argv: (0, "\n".join(f"line {i} of the outline" for i in range(mds.ORIENT_LINES + 50))))
    expect.equal("a long orientation is cut at ORIENT_LINES and says where the rest is",
                 (len(big.splitlines()), big.splitlines()[-1].startswith("(... cut at")), (mds.ORIENT_LINES + 1, True))
    try:
        mds.orient_text([present], run=lambda argv: (3, "boom"))
        failed = ""
    except RuntimeError as e:
        failed = str(e)
    expect.equal("a failed orient.py is an error naming its exit, never an empty block", ("exited 3" in failed, "boom" in failed), (True, True))
    expect.equal("a group naming no existing file says so, and runs nothing",
                 ("no existing file" in mds.orient_text(["src/NoSuchFile.cs"], run=run), len(calls)), (True, 1))
    # PB6558: wave 20262222's group A claimed 650 files whole; one orient.py command line of them was 39,962 characters
    # and Windows refused it (WinError 206). The run is bounded, the member-claimed sites go first, the rest is named.
    many = sorted(str(p.relative_to(mds.REPO)).replace("\\", "/") for p in (mds.REPO / "scripts").rglob("*.py"))
    assert len(many) > mds.ORIENT_FILES + 1, "the fixture needs more files than the bound"
    site, seen = many[-1], []
    bounded = mds.orient_text(many, run=lambda argv: (seen.append(argv), (0, "== x\n"))[1], sites={site: frozenset()})
    expect.equal("orient.py runs over at most ORIENT_FILES files, the member-claimed site first, and the block names the rest",
                 (len(seen[0]) - 2, seen[0][2], bounded.splitlines()[-1].startswith(f"(... {len(many) - mds.ORIENT_FILES} more")),
                 (mds.ORIENT_FILES, site, True))
    spec = mds.render(CFG, G, ["src/A.cs"], orient="ORIENT-BLOCK-HERE")
    expect.equal("render puts the orientation in the spec, the placeholder when none was computed",
                 ("ORIENT-BLOCK-HERE" in spec, mds.NO_ORIENT in mds.render(CFG, G, ["src/A.cs"])), (True, True))


def _ledger(entries):
    d = scratch_dir("mds-ledger-")
    (d / coord.DISPATCH_LEDGER).write_text(json.dumps({"groups": entries}), encoding="utf-8", newline="\n")
    return d


def case_040_a_group_whose_notes_or_members_are_in_flight_is_refused(expect):
    now = time.time()
    d = _ledger([{"wave": "5", "letter": "a", "slug": "w5a", "notes": ["PB9990007"], "files": ["src/A.cs"],
                  "members": {"src/A.cs": ["A.Run"]}, "at": now}])
    cfg = {**CFG, "groups": [{**G, "notes": "PB9990001", "file_set": ["src/A.cs"], "member_set": {"src/A.cs": ["A.Run"]}}]}
    refusals = mds.refused_overlaps(cfg, d, lambda ids: None)
    expect.equal("a group on the MEMBER a running dispatch edits is refused, the dispatch named (the renderer passes the "
                 "group's members)", (len(refusals), bool(refusals) and "w5a" in refusals[0]), (1, True))
    cfg1 = {**CFG, "groups": [{**G, "notes": "PB9990001", "file_set": ["src/A.cs"], "member_set": {"src/A.cs": ["A.Other"]}}]}
    expect.equal("a group on another member of that file is not (kb/Work PB6517: a shared file never holds)",
                 mds.refused_overlaps(cfg1, d, lambda ids: None), [])
    cfg_note = {**CFG, "groups": [{**G, "notes": "PB9990007", "file_set": ["src/Z.cs"]}]}
    expect.equal("a group on a running dispatch's NOTE is refused", len(mds.refused_overlaps(cfg_note, d, lambda ids: None)), 1)
    cfg2 = {**CFG, "groups": [{**G, "notes": "PB9990001", "file_set": ["src/Other.cs"]}]}
    expect.equal("a disjoint group is not", mds.refused_overlaps(cfg2, d, lambda ids: None), [])
    cfg3 = {**CFG, "wave": "5", "groups": [{**G, "letter": "A", "notes": "PB9990007", "file_set": ["src/A.cs"]}]}
    expect.equal("a re-render of the same wave's group is not an overlap", mds.refused_overlaps(cfg3, d, lambda ids: None), [])


def case_050_the_spec_names_the_dispatching_account_and_another_accounts_plan_is_refused(expect):
    # kb/Work PB6759: the implementer writes the dispatching account into its report, so each account's lanes take only
    # their own branches; a groups file planned under the other account renders nothing
    spec = mds.render(CFG, G, ["src/A.cs"])
    expect.equal("the spec tells the implementer to write its account lane into the report's Status line",
                 "**account:** `operator`" in spec, True)
    try:
        mds.render({k: v for k, v in CFG.items() if k != "account"}, G, ["src/A.cs"])
        missing = ""
    except KeyError as e:
        missing = str(e)
    expect.equal("a groups file with no account renders no spec: the KeyError names it", "account" in missing, True)
    d = scratch_dir("mds-account-")
    (d / "operator-session.json").write_text(json.dumps({"config_dir": str(d / "acct2")}), encoding="utf-8", newline="\n")
    groups = d / "groups.json"
    groups.write_text(json.dumps({**CFG, "scratch": str(d / "fleet"), "stop_file": str(d / "fleet" / "STOP-w9"),
                                  "account": "mythos", "groups": [G]}), encoding="utf-8", newline="\n")
    import io  # noqa: PLC0415
    import contextlib  # noqa: PLC0415
    import os  # noqa: PLC0415
    saved = os.environ.get("CLAUDE_CONFIG_DIR")
    os.environ["CLAUDE_CONFIG_DIR"] = str(d / "acct2")   # this process runs as the operator's account (lane `operator`)
    try:
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            rc = mds.main([str(groups), "--coord", str(d), "--no-orient", "--no-record"])
    finally:
        if saved is None:
            os.environ.pop("CLAUDE_CONFIG_DIR", None)
        else:
            os.environ["CLAUDE_CONFIG_DIR"] = saved
    expect.equal("a groups file planned for `mythos`, rendered by `operator`, is refused before anything is written",
                 (rc, "planned for account lane `mythos`" in out.getvalue(), (d / "fleet").exists()), (2, True, False))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
