# PB6470 step 1 (IoControlBinder) is built, and it is held until 27 1985 code reads are re-read (2026-11-30)

**Where it is.** Wave 20262218 group C built step 1. It is on the local branch `pb6470-step1-iocontrolbinder-w20262218c`, at
6124f275e9, cut from main c0edc06529. That branch also carries PB6473, because it was built on top of it.

**What it does.** `FileControlBinder.IoControl.cs` moves to `IoControlBinder.cs` (git mv), as the class `IoControlBinder`.
The class is made once, as `DataBinder.IoControl`, and every caller asks `Data.IoControl`. `ResolveFilesPass.Run` calls
`IoControl.ResolveApplyCommit()` right after `FileControl.ResolveFiles()`.

The step also:
- adds an `IoControlBinder` row to `ConfigurationBindersBoundaryDriftTests` and a new fact,
  `TheFileControlBinder_DeclaresNoMemberOf_TheIoControlBinder`;
- adds the new owner to `binder-member-readers.json`;
- re-spells 91 inventory rows to the new path, and re-sites `1985-GR-III.2-p121` through `record_verdicts`;
- re-spells the tolerated `StatementBinder` pair in `architecture-edges.json`;
- updates DESIGN-architecture-review §8.3 (as built, plus a per-type row);
- adds a step addendum.

**Evidence.**
- Oracle: `=== ARCH-ORACLE: IDENTICAL — 23899 cases (baseline c0edc06529f7, new f0f23ce2ae1d-dirty) ===`
- Witness loss: GREEN, 135 re-spelled, 1 retired.
- RepoDrift: 270/270 passed.

**Why it is not on the group's READY branch.** The gate's CODE READ LANDING audit is RED on it:
`code_read_landing.py` names 27 stored 1985 code reads that cite `FileControlBinder.IoControl.cs#BindIoControl`,
`#ScreenSameOperands`, `#ScreenSameClauses`, `#SameOccurrenceRule` and `#LinkSameRecordArea`. Examples:
- 1985-FMT-VII.2.13.2
- 1985-SR-VII.2.13.3-1 to -4
- 1985-GR-VII.2.13.4-1 and -2
- 1985-SR-XI.2.5.3-1 to -6
- 1985-GR-XIII.2.4.4-2

The red audit would have dropped PB6473 from the train along with it. An implementer cannot run the reader-and-refuter
re-read, so PB6473 went ahead alone.

**To land step 1.** Run the re-read on that branch:
1. `python scripts/spec/code_reads.py plan --edition 1985` lists the rows.
2. A reader and a refuter re-read each slice.
3. `code_reads.py import --replace` records the result.

This is the same remedy the SymbolTable decomposition trains used (train C, 71c4cbece0). After that, merge main and run the
gate.

**The rest of the target (steps 2 to 4).** The remaining halves share state, so each one needs a seam first:
- Resolve.cs reads `SuppressWhenOperands` and `_valueOfDataNames`. It also calls `ResolveFileCollating`,
  `ScreenRecordDelimiter` and `ScreenPaddingDataName`.
- The FD half shares `_reportNamesWritten` with the report section and with the CODE-SET pass.
- The collating resolver owns the two alphabet maps.

Each of those moves also orphans its own 1985 code reads: about 72 for `FileControlBinder.FileSection.cs`, 60 for
`FileControlBinder.cs` and 24 for `FileControlBinder.Resolve.cs`. Plan each step together with its re-read.
