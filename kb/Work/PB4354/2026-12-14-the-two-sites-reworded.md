# PB4354: the two sites are reworded

The note was retired with the workflow-tooling notes and its two sites kept their wording. Both now say what
`land_lane.wait_free` tests for an exit 12: the lane retries "once the worktree's gate lock is free".

- `scripts/orchestrator/land_lane.py`, `ACTION[FREE]`: the text `land_lane.py status`, `next_unit.py` and the
  session probe print.
- `docs/rearchitecture/DESIGN-orchestrator-loop.md`, section 4.9, the exit 12 row.

The sweep the note asks for (`git grep -n -i "linux gate" -- scripts docs .claude README.md`) found no other
present-tense claim that a landing waits on a Linux gate.

The wording mattered again on 2026-12-14: the Linux tool gained a record a landing reads (kb/Work PB7154), and a
reader of the old sentence would have taken the wait for part of that rule. A landing waits on no Linux run; the
landing lane's runner makes the run before the landing starts.
