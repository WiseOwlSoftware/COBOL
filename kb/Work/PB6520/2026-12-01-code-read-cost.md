## Not started in wave 20262249 group E: the split moves members that stored 1985 code reads name

Measured on main 56172dc27b. Renaming `FileStatus.cs` to `FileStatusCode.cs` moves every status constant that 30 stored 1985
code reads name (`AtEnd`, `RecordNotFound`, `OptionalFileNotFound`, `Success` and 15 more); moving `HostFile` out of
`FileSupport.cs` moves `Probe` and `PermitsWrite` (4 reads), and the fault classifier and I-O area sizing move
`IsFileSizeLimit` and `InputOutputAreaBuffer` (1 read each). `scripts/spec/code_read_landing.py` refuses each until the branch
carries its re-read (`code_reads.py import --replace`, a reader and a refuter). The inventory rows citing the two files (53
and 30) are re-sited by `record_verdicts` batches with `retire-witnesses`.

The parts that move no read-named member, and could land first in their own change: one file per public enum
(`FileOpenMode`, `FileSharing` and the rest: 7 inventory rows), `SharedAppendStream` to its own file (2 rows),
`CreateSortWork` to `SortRunFile`, `SyncDirectory` and the lock directory to `HostDirectory`, and `IsSharingRefusal`,
`IsAlreadyExists`, `IsRemoved` and `IsMediumBoundary` with `FileStatusCode.ForDeleteFileFailure`/`ForWriteFailure` to the
classifier (inventory rows only).
