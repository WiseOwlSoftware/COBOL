# PB2248: `worktree-wf_dd592772-57f-2` is to finish, with its 1985 code re-read (resume unit, 2026-12-01)

`prune_worktrees.py` lists `worktree-wf_dd592772-57f-2` (88e68ec636, report w20262221b-PB2248-report.md, BLOCKED) as a
DECISION row. `git cherry origin/main` marks 14 of its commits as absent from main, including the eleven it replayed
from the superseded `worktree-wf_b4c2565d-c5e-2`. Every targeted test is green. Its only red is the gate's CODE READ
LANDING audit: 32 stored 1985 code reads name members that the PB2306/PB2335 extracts moved.

**Decision: finish.** Its finisher runs the re-read lane: a reader and an independent refuter per row of
`code_reads.py plan --edition 1985`, then `code_reads.py import --replace` on the branch, then merge main and gate. It
waits on a dispatch that carries that lane (PB6510). PB6431's finisher waits on this branch through a same-member
collision on `KeyedConnector.LeaveTheRemovedFile`.
