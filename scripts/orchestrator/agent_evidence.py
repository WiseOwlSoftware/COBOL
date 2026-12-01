#!/usr/bin/env python3
"""agent_evidence.py — THE reader of a dispatched group's START EVIDENCE: the transcript of the agent working it (kb/Work PB6495).

WHY. The dispatch ledger records a group when its wave is planned, not when an agent takes it. On 2026-11-29 the agents
of wave 20262203 (groups A-F) died at their first model calls ("API Error: Connection refused"), their worktrees were
removed with no commit, and for about two hours the loop's PROGRESS and STALL lines called each group `running` from
the ledger record and a scratch directory alone; account 1 waited an hour on a report that could never come. A group's
state comes from evidence that an agent holds it, and that evidence is the agent's transcript.

WHERE IT IS. Claude Code keeps a session's transcripts under `<config dir>/projects/<main checkout key>/<session>/`
(`account.Account.project_dir`), for each account of `model_rules.json` `accounts.list` (the loop may run as either).
A subagent's transcript is `subagents/agent-<id>.jsonl`; a Workflow run's agents are under
`subagents/workflows/<run id>/agent-<id>.jsonl`, beside the run's `journal.jsonl` (one JSON object per line:
`started` with the agentId, then `result` when it returned or `failed` when it died) and each agent's
`agent-<id>.meta.json` (its `worktreePath`). The transcript's first line is the agent's prompt, and every prompt the
rolling wave and the hand dispatches give an implementer, a finisher or a reviewer names the group's dispatch spec,
`msg-w<wave>-<letter>.txt` (make_dispatch_specs.py; `SPEC_NAME`): that name binds the transcript to its group. The
transcript's mtime is the agent's last act (each model call appends to it).

Read-only and cheap: only transcripts modified at or after `since` are opened, and only their first line is read.

Usage:
    python scripts/orchestrator/agent_evidence.py [--since-hours N]     # the groups with an agent, and its state
    python scripts/self_tests.py --only scripts/selftests/orchestrator/agent_evidence/test_transcripts.py
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import pathlib
import re
import sys
import time

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import coord  # noqa: E402
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

#: The dispatch spec's file name (make_dispatch_specs.py writes `<scratch>\msg-w<wave>-<letter>.txt`); its first match in
#: an agent's prompt is the group the agent works.
SPEC_NAME = re.compile(r"msg-w(?P<wave>\d+)-(?P<letter>[a-z0-9]+)\.txt", re.I)
FIRST_LINE_MAX = 256 * 1024   # a prompt is at most a few tens of KB; a line longer than this is read no further
ENDED = ("result", "failed")  # the journal events that end an agent (it returned, or it died)
#: An agent that ended this long ago with no newer agent of its group has left the group: a rolling wave starts a group's
#: next agent (its retry, its reviewer, its review finisher, the next review round) the moment the last one returns
#: (kb/Work PB6495; the review lane's wave rule, PB6578 review R1-1).
ENDED_GRACE_MIN = 10
#: A running agent with no act this long holds its group no longer: every agent acts at least once per foreground wait
#: (580 s, MANDATORY-PRACTICES step 13), so this is three missed waits, a wave whose Workflow died with its journal open
#: (kb/Work PB6578 review R1-1).
HOLD_IDLE_MIN = 30


@dataclasses.dataclass(frozen=True)
class AgentRun:
    """One agent that holds a group: its transcript, its last act (the transcript's mtime), how it ended (`result`,
    `failed`, or None while it runs or when no Workflow journal records it) and the worktree it was given (None when
    no meta file names one)."""
    agent_id: str
    transcript: pathlib.Path
    last_act: float
    ended: str | None
    worktree: str | None

    def worktree_gone(self) -> bool:
        """Whether the agent's worktree is gone (the harness removes an isolated worktree with no change): an ended
        agent then left nothing to finish."""
        return bool(self.worktree) and not pathlib.Path(self.worktree).is_dir()


def holds_group(run: AgentRun | None, now: float) -> bool:
    """Does `run`, a group's NEWEST agent (group_agents), hold its group at `now`: it has not ended and acted within
    HOLD_IDLE_MIN, or it ended within ENDED_GRACE_MIN, when its wave may yet start the group's next agent (kb/Work
    PB6578 review R1-1: the review lane leaves a rolling wave's findings to the wave while the wave holds the group)."""
    if run is None:
        return False
    return (now - run.last_act) / 60 <= (ENDED_GRACE_MIN if run.ended else HOLD_IDLE_MIN)


def project_dirs(rules: dict | None = None) -> list[pathlib.Path]:
    """Every account's transcript directory for this repository's main checkout (an agent worktree's sessions are kept
    under the main checkout's key, `coord.main_checkout`). No git is run: the loop's ticks read files only."""
    import account  # noqa: PLC0415  (heavy; only when the real directories are asked for)
    rules = rules or coord.rules()
    repo = coord.main_checkout(coord.REPO) or coord.REPO
    return [account.by_name(row["name"], rules).project_dir(repo) for row in rules.get("accounts", {}).get("list") or []]


def _first_line(path: pathlib.Path) -> str:
    try:
        with open(path, "rb") as f:
            return f.readline(FIRST_LINE_MAX).decode("utf-8", "replace")
    except OSError:
        return ""


def _journal(run_dir: pathlib.Path, cache: dict[pathlib.Path, dict[str, str]]) -> dict[str, str]:
    """{agentId: its ending event} of one Workflow run's journal (none for a plain subagent directory)."""
    if run_dir not in cache:
        ends: dict[str, str] = {}
        try:
            text = (run_dir / "journal.jsonl").read_text(encoding="utf-8", errors="replace")
        except OSError:
            text = ""
        for line in text.splitlines():
            try:
                o = json.loads(line)
            except ValueError:
                continue
            if isinstance(o, dict) and o.get("type") in ENDED and o.get("agentId"):
                ends[str(o["agentId"])] = str(o["type"])
        cache[run_dir] = ends
    return cache[run_dir]


def _worktree(transcript: pathlib.Path) -> str | None:
    try:
        meta = json.loads(transcript.with_name(transcript.name[:-len(".jsonl")] + ".meta.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None
    return str(meta["worktreePath"]) if isinstance(meta, dict) and meta.get("worktreePath") else None


def group_agents(since: float, dirs: list[pathlib.Path] | None = None) -> dict[tuple[str, str], AgentRun]:
    """{(wave, lower-case letter): the NEWEST agent whose prompt names that group's dispatch spec}, over the transcripts
    of `dirs` (default `project_dirs()`) modified at or after `since`. The newest wins: a rolling wave's retry of a
    failed agent, or a group's reviewer after its implementer, is the one that holds the group now."""
    dirs = project_dirs() if dirs is None else dirs
    journals: dict[pathlib.Path, dict[str, str]] = {}
    out: dict[tuple[str, str], AgentRun] = {}
    for pdir in dirs:
        for pattern in ("*/subagents/agent-*.jsonl", "*/subagents/workflows/*/agent-*.jsonl"):
            for t in pdir.glob(pattern):
                try:
                    mtime = t.stat().st_mtime
                except OSError:
                    continue
                if mtime < since:
                    continue
                m = SPEC_NAME.search(_first_line(t))
                if not m:
                    continue
                key = (m["wave"], m["letter"].lower())
                if key in out and out[key].last_act >= mtime:
                    continue
                agent_id = t.stem[len("agent-"):]
                ended = _journal(t.parent, journals).get(agent_id) if t.parent.parent.name == "workflows" else None
                out[key] = AgentRun(agent_id, t, mtime, ended, _worktree(t))
    return out


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--since-hours", type=float, default=24.0)
    a = ap.parse_args(argv)
    for (wave, letter), r in sorted(group_agents(time.time() - a.since_hours * 3600).items()):
        state = r.ended or "running"
        print(f"w{wave}{letter}: agent {r.agent_id} {state}, last act {time.strftime('%Y-%m-%d %H:%M', time.localtime(r.last_act))}"
              f"{f', worktree {r.worktree}' + (' (gone)' if r.worktree_gone() else '') if r.worktree else ''}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
