## Entry 4688 — 2026-12-11 18:41 PST — The kept entry mutex of a sharing writer stops renaming its lock file on Windows (PB6964)

PB6964 kept the 1985 gate red on file-I/O programs (OBSQ3A-5A, SQ204A, SQ214A, IC114A) that sat 120 s with 1.3-3.6 s of processor time.
The observer's stacks (five captures over two gates) all stood inside `MoveFileEx` called from `LockFileHolder.Rename`, reached from
`SequentialConnector.Write` (the kept entry mutex of PB4387, which parks its lock file by renaming it twice per uncovered WRITE:
SQ214A, 4,000 records, about 8,000 journaled renames) and from the journal lock test. Re-probe: 24 copies of a 4,000-record sharing
writer on an idle host finish in 12 s, so the program is slow under a saturated volume rather than blocked on a holder.

The fix is at the mechanism: where share modes are mandatory the parked holder is a toggling holder (`ToggleLockFile`). Its file is two
bytes, opened with every share mode; byte 0 is its life (locked until the handle closes) and byte 1 its hold (locked while held).
Giving the byte back is one `UnlockFileEx`, taking it again one `LockFileEx`; the file keeps its name. A prober reads the two bytes
(a lock is mandatory against other handles), so `ProbeLockFile` answers Dead, Live or the new Idle without taking a lock that could make
a holder's own lock lose; a plain holder's file is refused at the open and reads Live as before. Unix keeps the rename. A hold that finds
its file no longer listed publishes afresh. DESIGN-runtime-library.md 2.2.2.3 is updated.

Tests: `SequentialEntryMutexParkingTests` (existing cases made host-aware; new: a handle that admits no rename on the mutex file does not
stand in the writer's way; a toggling file reads Live, Idle, Live, Dead). Targeted: 1337 Unit tests green over the sequential, journal,
region-lock and drift classes; NIST OBSQ, SQ2xx and IC114 differential cases 34 of 34.

