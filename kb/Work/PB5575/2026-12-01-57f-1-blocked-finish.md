# PB5575: `worktree-wf_dd592772-57f-1` is to finish, with its 1985 code re-read (resume unit, 2026-12-01)

`prune_worktrees.py` lists `worktree-wf_dd592772-57f-1` (488cede6b0, report w20262221a-PB5575-report.md, BLOCKED) as a
DECISION row. `git cherry origin/main` marks 25 of its commits as absent from main. It carries the superseded
predecessors of PB5575, PB2410, PB6219 and PB6285. Its only red is the gate's CODE READ LANDING audit: 61 stored 1985
code reads name members the work moved.

**Decision: finish.** Abandoning it would discard 25 finished commits that no other branch carries. Its finisher must
run the re-read lane: `code_reads.py plan --edition 1985`, a reader and an independent refuter per slice, and
`code_reads.py import --replace` on the branch. Then it merges main and gates. A plain implementer or finisher cannot
spawn the refuter, so this waits on a dispatch that carries the re-read lane (PB6510). Until it lands, the drain plan
holds many notes behind same-member collisions with this branch (`plan_wave.py --dry-run --drain`, 2026-12-01).
