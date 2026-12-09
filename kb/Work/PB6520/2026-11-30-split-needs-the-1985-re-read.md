# PB6520 — the split moves members that 33 stored 1985 code reads name; it lands only with their re-read (wave 20262228 group A)

**What happened.** Wave 20262228 group A made the split (commit 738027284f on `worktree-wf_3a809b99-013-1`, reverted on the same
branch): `FileSupport.cs` renamed `HostFile.cs`, `FileStatus.cs` renamed `FileStatusCode.cs`, one file per vocabulary enum,
`SharedAppendStream` in its own file, a `HostFaultClassifier` for the errno and HRESULT tables (with `FileStatusCode.ForDeleteFileFailure`
and `ForWriteFailure` as `HostFaultClassifier.DeleteFileStatus` and `WriteStatus`) and an `IoAreaSizing`. Unit (32,704) and file
I-O conformance (7,837) tests passed on it. `python scripts/gate.py --audits-only` was RED on CODE READ LANDING
(`scripts/spec/code_read_landing.py`, kb/Work PB6056): 33 stored 1985 code reads name 22 code locations in the two renamed files,
for example `src/WiseOwl.Cobol.Runtime/IO/FileStatus.cs#RecordNotFound` (1985-GR-VIII.4.5.4-9),
`src/WiseOwl.Cobol.Runtime/IO/FileSupport.cs#PermitsWrite` (1985-GR-VIII.4.4.4-13) and `FileSupport.cs#IsFileSizeLimit`
(1985-GR-IX.4.9.4-17). A landing that moves a member a stored read names is refused unless it carries the re-read.

**What the landing needs.** The split as made above, plus the re-read of those rows on the same branch
(`python scripts/spec/code_reads.py plan --edition 1985`, a reader and a refuter, `code_reads.py import --replace`), which is the
1985 code-read lane's work. Two parts of the target were not made and should not be: the lock-directory, directory-fsync and
sort-work moves to a `HostDirectory` and `SortRunFile`, because each asks the host a question or opens a stream and
`HostFileProbeDriftTests` keeps those in `HostFile` alone; for the same reason `IsAlreadyExists` and `IsDirectoryInTheWay` (which ask
whether a directory is at the path) stay in `HostFile` and call the classifier's `IsExistsRefusal`. A pure rename of the two files'
public members needs `python scripts/abi_pin.py repin` (no compiled module calls them).
