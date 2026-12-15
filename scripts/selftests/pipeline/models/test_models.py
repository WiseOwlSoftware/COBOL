#!/usr/bin/env python3
"""Cases of scripts/pipeline/models.py (DESIGN-pipeline.md 5.9; CLAUDE.md Ownership: a Mythos or Fable dispatch needs the
owner's explicit approval for that dispatch): the tier of a command is its `--model`, else its role's definition's; a
command of no frontier tier needs nothing; a frontier one with no approval naming its job is refused, one with an
approval consumes it, and a second dispatch of the same job (its resume) needs a second approval; an approval that names
no job, quotes no words of the owner or names no frontier model is refused with nothing written.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/models/test_models.py"""
from __future__ import annotations

import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

selftest_cases.subject(__file__)   # scripts/pipeline/models.py: its directory on the path
from pipeline import job_step, models  # noqa: E402

WORDS = "yes, run the grammar redesign on Fable for this one job"


def case_010_the_tier_of_a_command(expect):
    expect.equal("--model outranks the role; the role's definition decides without it; neither is ''",
                 (models.tier(job_step.claude_argv(["claude"], "cobol-reviewer", "m", "claude-fable-1")),
                  models.tier(job_step.claude_argv(["claude"], "cobol-implementer", "m")), models.tier(["claude", "-p"])),
                 ("claude-fable-1", "sonnet", ""))
    expect.equal("the frontier families are matched in any form of the name",
                 [models.frontier(m) for m in ("fable", "claude-fable-1", "Mythos", "opus", "sonnet")],
                 ["fable", "fable", "mythos", None, None])


def case_020_a_frontier_dispatch_consumes_one_approval_naming_its_job(expect):
    cdir = scratch_dir("models-approve-") / "coord"
    fable = job_step.claude_argv(["claude"], "cobol-finisher", "m", "fable")
    expect.equal("a command of no frontier tier needs no approval", models.require(cdir, "j1",
                                                                                     job_step.claude_argv(["claude"], "cobol-finisher", "m")), None)
    try:
        models.require(cdir, "j1", fable)
        refused = ""
    except models.NotApproved as exc:
        refused = str(exc)
    expect("with no approval the dispatch is refused, naming the job and the remedy",
           "j1" in refused and "models.py approve" in refused, refused)
    models.approve(cdir, "j2", "fable", WORDS, "operator")
    try:
        models.require(cdir, "j1", fable)
        other = ""
    except models.NotApproved as exc:
        other = str(exc)
    expect("an approval of another job approves nothing for this one", bool(other), other)
    models.approve(cdir, "j1", "fable", WORDS, "operator")
    got = models.require(cdir, "j1", fable)
    expect.equal("the approval naming the job is consumed, quoting the owner's words", got["owner_words"], WORDS)
    try:
        models.require(cdir, "j1", fable)
        second = ""
    except models.NotApproved as exc:
        second = str(exc)
    expect("the job's second dispatch (its resume) needs a second approval", bool(second), second)
    expect.equal("the record: j2's approval unconsumed, j1's consumed",
                 [(s.approval["job"], s.consumed is not None) for s in models.standing(cdir)], [("j2", False), ("j1", True)])


def case_030_an_approval_names_a_job_quotes_the_owner_and_a_frontier_model(expect):
    cdir = scratch_dir("models-refuse-") / "coord"
    refused = []
    for jid, model, words in (("", "fable", WORDS), ("j", "fable", " "), ("j", "opus", WORDS)):
        try:
            models.approve(cdir, jid, model, words, "operator")
        except ValueError as exc:
            refused.append(str(exc).split(" (")[0][:40])
    expect.equal("each refused, nothing written", (len(refused), models.entries(cdir)), (3, []))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
