# PB6520: the split carried onto main at 2026-12-09 (finisher of `worktree-wf_57dff069-506-1`)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

The branch was 2693 commits behind main when the resume unit decided to finish it (`2026-12-02-506-1-finish.md`).
`git merge origin/main` (never a rebase) met 52 conflicts; each was resolved against both sides' intent:

- **The split's homes kept, main's edits carried into them.** Main's PB6973 history strip and PB6850
  `[GeneratedCodeCallable]` attributes had landed on `FileSupport.cs` and `FileStatus.cs`; they were applied to the
  per-type files the split made (a three-way merge per type block against the base), and `comment_history.py strip`
  was run over the split's files as main's pass did to their source (comment-only: `comment_history.py same HEAD` GREEN).
- **Main's newer code kept, with the moved member's new home:** `FileControlBinder` (main's `IntegerOperands`),
  `KeyedConnector.AreaPages` and `PageHeader.PageSize = 4096` (PB6543's wire literal) now name `IoAreaSizing`;
  `SequentialIoEmitter.cs` and `KeyedConnector.DeadOwners.cs`, deleted on main, took their one rename to their new homes
  (`Lowering/Verbs/FileRegistrationEmitter.cs`, `DeadOwnerSettle.cs`).
- **Main's new tests:** `OpenModeMachineBoundaryDriftTests` skips `FileStatusCode.cs` (the status values' renamed home);
  `StorePageSizeDriftTests` tolerates the page layer's edge to `HostFaultClassifier` (it was `HostFile`; the size-limit
  classification moved with the split; kb/Work PB6519 still takes the edge away).
- **Measured, never hand-merged:** `abi_pin.py repin` on main's pin (no member a generated program can call moved: none
  carries `[GeneratedCodeCallable]`); `audit_code_citations.py --write-baseline` on main's baseline, 1727 -> 1715.
- **Rows:** the code-read store was taken from main and `code_reads.py resite --edition 1985 --all --base origin/main`
  re-sited 31 reads (46 entries; the branch's earlier re-site records carried digests main's store no longer matches);
  `code_read_landing.py` then printed `no stored code read names code this change moves or rule text this change changes`.
  The inventory rows main had changed were re-sited by batches built from the merged rows (2023 14, 1985 5, 2002 1;
  GAP 0 -> 0, 0 -> 0, 2558 -> 2558); no row's code-location names `FileSupport.cs` or `IO/FileStatus.cs`.
