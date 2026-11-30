#!/usr/bin/env python3
# SELF-TEST-CLOCK: real — the planted transcripts' modification times are compared with the clock's `since`
"""Cases of agent_evidence.py (kb/Work PB6495): a group's agent is the newest transcript whose prompt names the group's
dispatch spec; a Workflow journal says how it ended; its meta file names its worktree, which may be gone.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/agent_evidence/test_transcripts.py"""
from __future__ import annotations

import json
import os
import sys
import time

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

ae = selftest_cases.subject(__file__)   # scripts/orchestrator/agent_evidence.py

NOW = time.time()


def _world():
    root = scratch_dir("agent-evidence-")
    pdir = root / "projects" / "E--COBOL"
    run = pdir / "s1" / "subagents" / "workflows" / "wf_1"
    run.mkdir(parents=True)
    plain = pdir / "s2" / "subagents"
    plain.mkdir(parents=True)
    live_wt = root / "wt-live"
    live_wt.mkdir()

    def agent(where, aid: str, prompt: str, age_min: float, worktree=None) -> None:
        t = where / f"agent-{aid}.jsonl"
        t.write_text(json.dumps({"type": "user", "message": {"content": prompt}}) + "\n{}\n", encoding="utf-8", newline="\n")
        os.utime(t, (NOW - age_min * 60, NOW - age_min * 60))
        if worktree is not None:
            (where / f"agent-{aid}.meta.json").write_text(json.dumps({"worktreePath": str(worktree)}), encoding="utf-8", newline="\n")

    agent(run, "a1", r"Your dispatch spec is the file E:\c\scratch\msg-w5-a.txt — read it", 30, root / "wt-gone")
    agent(run, "a2", r"Your dispatch spec is the file E:\c\scratch\msg-w5-a.txt — read it", 10, live_wt)   # A's retry
    agent(run, "b1", r"spec E:\c\scratch\msg-w5-b.txt", 40, root / "wt-gone-b")
    agent(plain, "c1", r"The implementer's dispatch spec is E:\c\scratch\MSG-W5-C.txt: read it", 5)
    agent(plain, "x1", "no spec named here", 1)
    agent(plain, "old", r"msg-w4-a.txt", 600)                                                             # before `since`
    (run / "journal.jsonl").write_text("\n".join(json.dumps(o) for o in (
        {"type": "launched"}, {"type": "started", "agentId": "a1"}, {"type": "failed", "agentId": "a1"},
        {"type": "started", "agentId": "b1"}, {"type": "failed", "agentId": "b1"}, {"type": "started", "agentId": "a2"},
        "not an object")) + "\nnot json\n", encoding="utf-8", newline="\n")
    return ae.group_agents(NOW - 120 * 60, [pdir, root / "missing"]), live_wt


def case_010_a_group_is_bound_to_its_agent_by_its_spec_name(expect):
    got, _ = _world()
    expect.equal("each group with an agent since `since`, bound by the spec name in its prompt (any case), and no other",
                 sorted(got), [("5", "a"), ("5", "b"), ("5", "c")])


def case_020_the_newest_agent_holds_the_group_and_the_journal_says_how_it_ended(expect):
    got, live_wt = _world()
    a, b, c = got[("5", "a")], got[("5", "b")], got[("5", "c")]
    expect.equal("the newest agent of a group holds it (a retry after a failure), running while its journal names no end",
                 (a.agent_id, a.ended, a.worktree, a.worktree_gone()), ("a2", None, str(live_wt), False))
    expect.equal("a Workflow agent the journal records as failed has ended, and its removed worktree is gone",
                 (b.ended, b.worktree_gone()), ("failed", True))
    expect.equal("a plain subagent has no journal and no meta: its end is unknown and no worktree is named",
                 (c.ended, c.worktree, c.worktree_gone()), (None, None, False))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
