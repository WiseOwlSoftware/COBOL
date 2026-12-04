## PB6755: a MERGE GIVING write failure leaves the file open by determination (d), pinned

Re-probe of the 1985 re-read's observation (indexed GIVING file, duplicate key, no USE procedure: MERGE answers 21, then SORT
GIVING and OPEN answer 41): reproduces, and is the recorded PB993 determination (d) of D-SORT-IMPLICIT-TRANSFERS, that a
terminated statement performs none of its remaining implicit functions, so the as-if CLOSE (GR11c, GR12c, GR15c) is skipped.
A trial emitter change that closed the file on termination turned the existing `pb837_sort_implicit_io_status` golden red
(`G-AFTER=71` became `00`) and a `pb993` leg (`L8-AFTER=48` became `42`, repaired with an is-open guard) before it was
reverted: the determination rests on MERGE GR6 closing files only where it says so. No compiler change. Added the missing
witness, `14.9.24-MERGE/pb6755-merge-giving-failed-write-leaves-open` (85) and its `-2002` twin: the program's CLOSE of the
file after the failed MERGE answers 00 and a later SORT GIVING reuses it. Note PB6755 closed with the verdict.
