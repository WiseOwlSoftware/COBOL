#!/usr/bin/env python3
"""Self-test for dispatch_guard.py — a loop unit launches no fleet after its supervisor's STOP-UNIT, a write-capable agent is
not dispatched into a worktree another holder's live lease holds (DESIGN-landing-pipeline.md section 9.1), read through
the stale layer a killed gate leaves over it, and the hook refuses nothing else: how a session delegates is its own
judgment (kb/Work PB5112).
Run: python scripts/hooks/test_dispatch_guard.py"""
import json
import os
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
from scratch_repo import ScratchRepo, scratch_dir  # noqa: E402  (scripts/: the one scratch fixture)
from pipeline import worktree_lease  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

ensure_utf8()

HOOK = pathlib.Path(__file__).with_name("dispatch_guard.py")
TMP = scratch_dir("test-dispatch-guard-")
COORD = TMP / "coord"   # the hook reads STOP-UNIT there: never the real coordination directory from a test
COORD.mkdir()
TRANSCRIPT = TMP / "session.jsonl"   # a session that loaded no skill at all: nothing the hook reads any more
TRANSCRIPT.write_text(json.dumps({"type": "tool_use", "name": "Bash", "input": {"command": "ls"}}) + "\n",
                      encoding="utf-8", newline="\n")


def agent(role: str, prompt: str) -> dict:
    return {"tool_name": "Agent", "tool_input": {"subagent_type": role, "prompt": prompt},
            "transcript_path": str(TRANSCRIPT)}


WORKFLOW = {"tool_name": "Workflow", "tool_input": {"script": "export const meta = {}"}, "transcript_path": str(TRANSCRIPT)}
IMPLEMENTER = agent("cobol-implementer", "Fix PB1 at its root; the note names the site.")   # an inline brief
FINISHER = agent("cobol-finisher", "Resolve the conflict in x.cs and land it")
REFUTER = agent("cobol-refuter", "Try to overturn this verdict")

# The cases choose the session kind themselves (UNIT adds COBOL_LOOP_UNIT), so the caller's own kind never leaks in: a gate
# run inside a loop unit made the "attended session" case a loop unit and turned this self-test red on a correct hook.
#
ATTENDED = {k: v for k, v in os.environ.items() if k != "COBOL_LOOP_UNIT"} | {"COBOL_COORD_DIR": str(COORD)}
UNIT = dict(ATTENDED, COBOL_LOOP_UNIT="wave")


PASSES, REFUSED = 0, 2   # the hook's two answers; any other exit code is the hook crashing, which no case expects


def answer(payload: object, env: dict) -> int:
    """The hook's exit code for one call (kb/Work PB5112 a case that only asked "was it refused?" counted a
    crash, exit 1, as a pass, and three planted mutants survived)."""
    r = subprocess.run([sys.executable, str(HOOK)], input=payload if isinstance(payload, str) else json.dumps(payload),
                       capture_output=True, text=True, timeout=180, env=env)
    return r.returncode


# No rule about delegating (kb/Work PB5112): with no skill loaded and a hand-written brief, every dispatch passes.
FREE = [
    ("attended: a Workflow with no skill loaded passes", WORKFLOW, ATTENDED, PASSES),
    ("attended: an implementer with an inline brief passes", IMPLEMENTER, ATTENDED, PASSES),
    ("attended: a finisher with an inline brief passes", FINISHER, ATTENDED, PASSES),
    ("attended: a read-only role passes", REFUTER, ATTENDED, PASSES),
    ("loop unit, no STOP-UNIT: a Workflow passes", WORKFLOW, UNIT, PASSES),
    ("loop unit, no STOP-UNIT: an implementer passes", IMPLEMENTER, UNIT, PASSES),
    ("another tool is not guarded", {"tool_name": "Bash", "tool_input": {"command": "ls"}}, UNIT, PASSES),
    ("unparseable input never wedges a session", "not json", UNIT, PASSES),
]
# The one rule: in a LOOP UNIT with STOP-UNIT present, no fleet launch; a read-only role still passes, and
# an attended session sharing the coordination directory is never refused.
STOPPED = [
    ("loop unit after STOP-UNIT: a Workflow is refused", WORKFLOW, UNIT, REFUSED),
    ("loop unit after STOP-UNIT: an implementer is refused", IMPLEMENTER, UNIT, REFUSED),
    ("loop unit after STOP-UNIT: a finisher is refused", FINISHER, UNIT, REFUSED),
    ("loop unit after STOP-UNIT: a read-only role passes", REFUTER, UNIT, PASSES),
    ("attended session, the loop's STOP-UNIT present: a Workflow passes", WORKFLOW, ATTENDED, PASSES),
    ("attended session, the loop's STOP-UNIT present: an implementer passes", IMPLEMENTER, ATTENDED, PASSES),
]

# The two-takers incident (account 2 items 3 and 7): a lane's finisher holds the worktree's lease, and an operator's hand
# dispatch names the same worktree. It is refused before the agent exists; the holder's own dispatch, which carries the
# lease's id, a read-only role, a dispatch naming another worktree, and a dispatch after the lease ends all pass.
REPO = ScratchRepo.init(TMP / "repo")
REPO.commit("base", {"a.txt": "a"})
WT = TMP / "worktrees" / "agent-x"
REPO.worktree(WT, branch="topic")
OTHER = TMP / "worktrees" / "agent-y"
REPO.worktree(OTHER, branch="other")
LEASE = worktree_lease.take(WT, "job", "review-lane F1", "conflict finisher", worktree_lease.heartbeat_file(WT, "F1"),
                            coord_dir=TMP / "lease-coord")
LEASED = [
    ("a finisher dispatched into a leased worktree is refused", agent("cobol-finisher", f"Resume the merge in {WT}"),
     ATTENDED, REFUSED),
    ("a general agent dispatched into it by a forward-slash path is refused",
     agent("general-purpose", f"cd {WT.as_posix()} && fix it"), ATTENDED, REFUSED),
    ("the holder's own dispatch, carrying the lease's id, passes",
     agent("cobol-finisher", f"Work in {WT} under lease {LEASE.id}"), ATTENDED, PASSES),
    ("a read-only reviewer of the leased worktree passes", agent("cobol-reviewer", f"Review {WT}"), ATTENDED, PASSES),
    ("a dispatch into another worktree passes", agent("cobol-finisher", f"Resume in {OTHER}"), ATTENDED, PASSES),
]

# A gate killed over a lease leaves its layer on top of the lock, stale (its pid gone): the guard reads the lock's live
# holder through it (worktree_lease.live_holder). Over an implementer's live lease the implementer still holds the
# worktree and a second agent is refused; over a stale lease nothing holds it.
UNDER = TMP / "worktrees" / "agent-under"
REPO.worktree(UNDER, branch="under")
IMPL = worktree_lease.take(UNDER, "implementer", "pb1-branch", "an implementer", worktree_lease.implementer_heartbeat(UNDER),
                           coord_dir=TMP / "lease-coord")
GONE = {"pid": 2 ** 31 - 3, "started_at": IMPL.taken}
DEAD_GATE = worktree_lease.take(UNDER, "gate", "gate.py", "a gate killed mid-run", GONE, present=IMPL.id,
                                coord_dir=TMP / "lease-coord")
QUIET_DIR = TMP / "worktrees" / "agent-quiet"
REPO.worktree(QUIET_DIR, branch="quiet")
QUIET_FILE = TMP / "quiet-heartbeat"
QUIET_FILE.write_text("", encoding="utf-8", newline="\n")
LONG_AGO = 1_000_000_000   # long past: an implementer that has written nothing in its worktree since
os.utime(QUIET_FILE, (LONG_AGO, LONG_AGO))
STALE = worktree_lease.Lease("L-quiet", "implementer", "pb2-branch", worktree_lease.boot_time(),
                             "2001-09-09T01:46:40+00:00", "an implementer gone quiet",
                             {"files": [str(QUIET_FILE)], "quiet_s": worktree_lease.IMPLEMENTER_QUIET_S})
worktree_lease.lock_path(QUIET_DIR).write_text(
    worktree_lease.Lease(DEAD_GATE.id, "gate", "gate.py", worktree_lease.boot_time(), IMPL.taken, "a gate killed mid-run",
                         GONE, STALE.reason()).reason() + "\n", encoding="utf-8", newline="\n")
LAYERED = [
    ("a dead gate's layer over an implementer's live lease: a finisher dispatched there is refused",
     agent("cobol-finisher", f"Resume the merge in {UNDER}"), ATTENDED, REFUSED),
    ("the implementer's own dispatch there, carrying its lease's id, passes",
     agent("cobol-implementer", f"Work in {UNDER} under lease {IMPL.id}"), ATTENDED, PASSES),
    ("a dead gate's layer over a stale lease: nothing holds the worktree, and a dispatch there passes",
     agent("cobol-finisher", f"Resume the merge in {QUIET_DIR}"), ATTENDED, PASSES),
]

fails = [f"{n} (exit {got})" for n, p, env, want in FREE if (got := answer(p, env)) != want]
fails += [f"{n} (exit {got})" for n, p, env, want in LEASED if (got := answer(p, env)) != want]
fails += [f"{n} (exit {got})" for n, p, env, want in LAYERED if (got := answer(p, env)) != want]
worktree_lease.release(WT, LEASE.id)
if (got := answer(agent("cobol-finisher", f"Resume the merge in {WT}"), ATTENDED)) != PASSES:
    fails.append(f"a dispatch after the lease is released passes (exit {got})")
(COORD / "STOP-UNIT").write_text("", encoding="utf-8", newline="\n")
fails += [f"{n} (exit {got})" for n, p, env, want in STOPPED if (got := answer(p, env)) != want]
(COORD / "STOP-UNIT").unlink()
# The hook writes nothing: the coordination directory holds what the test put there, and no more.
if sorted(p.name for p in COORD.iterdir()):
    fails.append("the hook wrote into the coordination directory")
for n in fails:
    print(f"FAIL: {n}")
TOTAL = len(FREE) + len(STOPPED) + len(LEASED) + len(LAYERED) + 2
print(f"dispatch guard self-test: {TOTAL - len(fails)}/{TOTAL} cases OK")
sys.exit(1 if fails else 0)
