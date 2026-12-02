# PB6520 — what the split moved, and the three moves it did not make (wave 20262228 group A)

**Moved.** `FileSupport.cs` is `HostFile.cs` (the file is named for its type) and `FileStatus.cs` is `FileStatusCode.cs`. Each public
vocabulary enum has its own file (`FileOpenMode.cs` with its phrase enum `OpenTapePhrase`, `FileSharing.cs`, `FileLockMode.cs`,
`FileRecordLock.cs`, `WriteAdvance.cs` with `WriteAdvanceKind`, `FileRetryKind.cs`, `FilePresence.cs`) and `SharedAppendStream` has
its own. `HostFaultClassifier` takes the errno and HRESULT tables and the pure classifications (`IsSharingRefusal`,
`IsExistsRefusal`, `IsRemoved`, `IsMediumBoundary`, `IsFileSizeLimit`), and the two status mappings leave `FileStatusCode`
as `HostFaultClassifier.DeleteFileStatus` and `HostFaultClassifier.WriteStatus`, so the I-O status vocabulary has no edge into the
host. `IoAreaSizing` takes the input-output area size, the default count, the RESERVE limit and `InputOutputAreaBuffer`. Every
caller names the new owner (no alias); `RuntimeAbi.pin` was re-measured with `abi_pin.py repin` (no compiled module calls a moved
member: the compiler reads `IoAreaSizing.MaxInputOutputAreas` at bind time only).

**Not moved, and why (decision).** The target also moved `SyncDirectory` and the lock directory to a `HostDirectory`, and
`CreateSortWork` to `SortRunFile`. Each asks the operating environment a question or opens a stream, and two pinned rules make
`HostFile` the ONE home of exactly that: `HostFileProbeDriftTests` (no `File.Exists`, `File.GetAttributes` or stream open anywhere
else under `Runtime/IO`, kb/Work PB323, PB713) and `SharedExtendOpenDriftTests` (one stream-open home). A second host-question type
would be a second place a hand-written probe can answer "absent" to a refusal, which is the defect those rules exist to stop. For
the same reason `IsAlreadyExists` and `IsDirectoryInTheWay`, which ask the host whether a directory is at the path, stay in
`HostFile` and call `HostFaultClassifier.IsExistsRefusal` for the host's word. What remains in `HostFile` is one job: the host
layer's questions and handles (probes, identity, lock-file primitives, directory fsync, stream opens by role).
