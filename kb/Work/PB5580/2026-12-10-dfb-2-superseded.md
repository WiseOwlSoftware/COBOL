# PB5580: account 1's branch `worktree-wf_d1fa6548-dfb-2` is superseded by main (decision, 2026-12-10)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision.

`worktree-wf_d1fa6548-dfb-2` is ABANDONED, superseded by main: PB5580 landed through other branches (DEVLOG 4393, 4420, 4429,
4583), and main holds everything this branch carries.

Evidence, read 2026-12-10 against origin/main 40861371e6:
- `git cherry origin/main worktree-wf_d1fa6548-dfb-2`: three of its five commits (63769c117b, 4d709837b6, ee90a448d2) are
  patch-equivalent to commits on main.
- The other two (ab71f94b83, the copy-model emission; 46fdcc15c5, goldens, docs and the decision addendum) are on main in
  later form. Main has every golden 46fdcc15c5 adds: `pb5580_multiple_inheritance`, `pb5580-final-inherited-twice`,
  `pb5580-inherited-prototypes-conflict`, `oo-inherits-diamond` (under `conformance-suite/cases/11.3-CLASS-ID/`) and
  `pb5580-super-through-copy`. Main also has `kb/Work/PB5580/2026-12-03-decision-copy-model-limits.md`. The one shape
  without a golden on main, the refusal of a copy of an imported class (`pb5580-inherited-copy-unavailable`), is held by
  `ExternalRepositoryClassImportTests.TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable` and by the
  note's hold (`2026-12-09-decision-held-for-the-copy-redesign.md`, design note PB6969).
- Its source files (`CodeGen/ProgramEmitter.cs`, `CodeGen/Verbs/OoEmitter.cs`) no longer exist on main, which moved the back
  end since 2026-12-03. A finisher would re-derive work main already carries.

Wave w20262322a's in-flight group (PB5577, PB5580) named this branch as continued work. With the branch gone, PB5577's
remaining stages (S3 to S5) are free for the planner.
