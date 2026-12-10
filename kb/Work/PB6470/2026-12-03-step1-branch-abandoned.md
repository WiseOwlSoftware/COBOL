# PB6470: the held step-1 branch is abandoned to break a hold cycle (resume unit, 2026-12-03)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged. It reverses
`2026-12-02-step1-on-5c6064908b-finish.md`.

`pb6470-step1-on-5c6064908b-w20262256a` ABANDONED: it cannot land and it holds other work. Its only unique commits are
two WIP checkpoints, d0c952841d (IoControlBinder extracted, re-applied from 4c5f6779f0) and d9b2764f21 (7 of 27 stored
1985 code reads re-sited). Everything else on it is `worktree-wf_57dff069-506-1` (PB6520), which stays to finish.

Why: the branch lands only after 20 stored 1985 code reads are re-read by a reader and a refuter, and no dispatch carries
that lane (kb/Work PB6510, open). Meanwhile the partition reads it as a DECISION holder of `FileControlBinder` and
`DataBinder` members. The dry plans of 2026-12-03 at origin/main c665d941ff
(`E:\COBOL-coord\scratch\plan-wave-resume-dry.log`, `plan-wave-resume-dry-pb1754.log`) hold PB5575, PB5577, PB5761,
PB6598, PB3236, PB6331, PB6301, PB6431, PB6502 and PB6312 on it. PB5575 heads `work.py next`. It also closes a cycle:
PB6470 and PB6520 wait on `train-20261203T073602Z`, which `worktree-wf_f57ded5e-f53-1` (PB5761) replays, and PB5761 waits
on this branch. Two WIP commits of a mechanical extraction, already re-applied twice, are worth less than that hold.

Step 1 is redone fresh as `2026-12-01-code-read-cost.md` lays out (one wave per partial, IoControlBinder first, each with
its re-read lane) once PB6510 gives the planner a dispatch that carries the lane. The tip d9b2764f21 is named here so its
diff can be read from the object store while it survives.
