**2026-12-10: the cost is the per-record kept-endpoint rename; no code fix without a protocol change.** Re-probe: a 4000-record
sharing writer (SQ214A shape, LOCK MODE IS AUTOMATIC), 24 copies in parallel on an unloaded host, finished in 12 s, all exit 0;
no block reproduced. The five stack sightings (the two 2026-12-10 first-stack addenda) all sit in `LockFileHolder.Rename`
(MoveFileEx / GetFileAttributesEx): `SequentialConnector.CommitControl.cs#TryHoldKeptEntryMutex` takes the entry mutex per
uncovered WRITE and `SidecarRegionLocks.ParkingForPath` parks the sidecar by renaming it twice per record (about 8000 renames
for SQ214A). Under a gate that saturates the disk and Defender each rename is slow, so the program is slow, not stuck.

Why no fix here: the held state of a Windows sidecar is the file's NAME (the holder opens FileShare.Delete only and probes read
Live while the stream is open), so removing the per-record rename changes the cross-process protocol (DESIGN-runtime-library.md
2.2.2.3; MANDATORY-PRACTICES I11 tests for each abnormal path). A timeout or retry is not the cause fix.

Exact next step: (1) a second stack sample plus an I/O counter in `tests/_shared/ProcessObserver.cs` / `HungChildStacks.cs`, so
the next sighting says slow versus blocked; (2) a design note and implementation of a held state that does not move the file
(byte-range locks on a stable sidecar, the probes reading the range), with I11 tests for every abnormal path. Status stays `open`.
