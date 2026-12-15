#!/usr/bin/env python3
"""PreToolUse hook (matcher Agent|Workflow) — two refusals, each a harm a dispatch would cause before the agent exists.

1. WIND-DOWN. In a unit of the orchestrator loop (the supervisor exports COBOL_LOOP_UNIT), a Workflow call or an
   implementer or finisher Agent call is refused while the supervisor's wind-down signal <coord>/STOP-UNIT exists: wave
   1038's unit started an eight-implementer Workflow 17 s after STOP-UNIT and the loop's fleet stop, and all eight
   returned SPLIT before any work. An attended session sharing the coordination directory is never refused, and neither
   is a read-only or mechanical role.
2. A LEASED WORKTREE (DESIGN-landing-pipeline.md section 9.1). An Agent call of a write-capable role whose
   prompt names a linked worktree whose live holder is a lease (scripts/pipeline/worktree_lease.py `live_holder`, the lock read
   through its stale layers) is refused unless the prompt carries that lease's id: the starter that took the lease
   writes its id into the brief, so an operator's hand dispatch into a
   worktree a lane's finisher or another agent works in is refused before the agent exists (a hand finisher and the
   decide unit's finisher once ran in one worktree at once).

Neither rule says WHEN or HOW a session delegates: the owner removed every such rule (kb/Work PB5112: "You decide when
to delegate"), so this hook does not check that the `workstream` skill is loaded or that an implementer's brief is a
rendered, checked spec.

Exit 2 blocks the call and returns stderr to the agent. Anything unparseable passes (a hook must never wedge a session).
The hook writes NOTHING.
"""
import json
import os
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "orchestrator"))
import coord  # noqa: E402  (the one definition of STOP-UNIT and the loop-unit marker)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams and worktree_lease
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import worktree_lease  # noqa: E402  (THE worktree lease: its reader and its liveness)

#: The roles that start write-capable work: with a Workflow, the calls a winding-down unit may not make.
FLEET_ROLES = {"cobol-implementer", "cobol-finisher"}
#: The roles that cannot write in a worktree (their agent definitions deny it): a leased worktree does not refuse them.
READ_ONLY_ROLES = {"cobol-reviewer", "cobol-refuter", "cobol-adjudicator", "cobol-locator", "Explore", "Plan",
                   "claude-code-guide", "web-fetch"}
#: A linked worktree's path as a prompt writes it: an absolute path through a `worktrees` directory to the tree's name.
WORKTREE_PATH = re.compile(r"(?:[A-Za-z]:)?[\\/][^\s'\"`<>|*?]*?[\\/]worktrees[\\/][A-Za-z0-9._-]+")


def leased_refusal(prompt: str) -> str | None:
    """The refusal for a prompt that names a worktree whose live holder is a lease it does not present, else None. The
    holder is the lock read through its stale layers (worktree_lease.live_holder): a gate killed over an implementer's
    lease leaves the implementer holding the worktree."""
    for path in dict.fromkeys(m.group(0) for m in WORKTREE_PATH.finditer(prompt)):
        try:
            lease = worktree_lease.worktree_holder(path).lease
        except (worktree_lease.NotLinked, OSError):
            continue
        if lease is not None and lease.id not in prompt:
            return (f"DISPATCH GUARD: {path} is leased: {lease.describe()} (kb/Work PB7079). Two agents in one worktree "
                    f"race each other's commits and gates, so no second one starts there. Wait for the holder to end "
                    f"(`python scripts/pipeline/worktree_lease.py show {path}`), or dispatch into a worktree of its own; a "
                    f"dispatch the holder itself makes carries the lease's id in its prompt.")
    return None


def main() -> int:
    try:
        data = json.load(sys.stdin)
    except Exception:  # noqa: BLE001
        return 0
    tool = data.get("tool_name", "")
    args = data.get("tool_input") or {}
    if tool not in ("Agent", "Workflow"):
        return 0
    role = args.get("subagent_type", "") if tool == "Agent" else ""
    if (tool == "Workflow" or role in FLEET_ROLES) and os.environ.get(coord.LOOP_UNIT_ENV) and coord.stop_unit().exists():
        print(f"DISPATCH GUARD: the supervisor has signalled this {os.environ[coord.LOOP_UNIT_ENV]} unit's wind-down "
              f"({coord.stop_unit()} exists): launch no fleet. Write the handoff naming the plan (its specs and args file "
              "are reusable) and every branch, then end; a fresh unit launches it (kb/Work PB2597, units/common.md).",
              file=sys.stderr)
        return 2
    if tool == "Agent" and role not in READ_ONLY_ROLES:
        try:
            why = leased_refusal(str(args.get("prompt") or ""))
        except Exception:  # noqa: BLE001 — a hook must never wedge a session
            why = None
        if why:
            print(why, file=sys.stderr)
            return 2
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
