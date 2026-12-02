# PB6519 — the Host move follows the PB6520 finisher (wave 20262265 group A)

**Not made, and why.** PB6520's split of `FileSupport.cs` (into `HostFile.cs`, `HostFaultClassifier.cs`,
`IoAreaSizing.cs`, `SharedAppendStream.cs` and one file per enum) is done on the SPLIT branch `worktree-wf_57dff069-506-1`
(a0333bc2ba), together with the re-site of its 33 stored 1985 code reads (`code_reads.py resite`, kb/Work PB6614) and 70
inventory rows. A finisher for that branch is planned (kb/Work PB6520 addendum 2026-12-02). This move needs the same
types in a `Runtime.IO.Host` namespace and folder. Made on main now, it would rewrite every file that branch rewrites.

**What the move costs after that branch lands.** The move changes a namespace and a folder, and leaves each member's
tokens unchanged. So the stored reads that name the moved members are pure moves, kept by `code_reads.py resite` with no
re-read (PB6614). That is unlike the split this note's 2026-12-01 addendum feared. The inventory rows whose
`code-location` names the moved files are re-sited by `record_verdicts` batches.
