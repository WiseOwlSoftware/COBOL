## Entry 4467 — 2026-12-06 23:09 PST — A contained program's I/O on a container's global record has a Place for every item it writes (PB6752)

At `--std 85` a contained program's WRITE or REWRITE of a record that is a global name (its own GLOBAL clause) under an FD
with no GLOBAL clause crashed in `PlaceTable.Of` when the file had FILE STATUS (exit 70, "no Place was built for data item
'SST'"). Below 2002 `StatementValidation.ResolveRecordName` hands the contained program the container's file
(§1985:X.4.6.4 GR2; the §2023:14.9.51.3 SR21 refusal begins at 2002), but `DataBinder.GlobalOperandRoots`, the one list of
container roots a contained unit bridges and places beyond the global names, read a file's clause operands only when the FD
was GLOBAL.

**Re-probe.** The repro, the relative and indexed probes (`c3-global-rel*.cob`) and a RELEASE probe on an SD whose record is
global ran on this tree before and after. Before: exit 70 on the sequential repro. After: `G[INNERREC] 00`, and the others
print their records with status 00.

**Fix.** At the one place that builds the list: `GlobalOperandRoots` now also takes, for a non-GLOBAL file with a global-name
record, the file's `ClauseOperandItems` (FILE STATUS, RELATIVE KEY, ASSIGN USING, DEPENDING ON, LINAGE) and its non-global
record roots (the record area when the FD's other level-01 entries are not global). `PlaceTablePass` (places) and
`InheritStep` (bridges, member-name reservation) read the same list, so no emitter changed. At 2002 and later the same source
is still refused COBOL1757 before any table is built.

**Sweep.** The arm is reached by the verbs that name a record: WRITE, REWRITE (sequential, relative, indexed) and RELEASE.
READ, DELETE, START, OPEN and CLOSE name the file, which a non-GLOBAL FD never makes visible, so they do not take the arm.

**Goldens.** `pb6752-seq-write-rewrite-status`, `pb6752-rel-write-rewrite-status` (non-global RELATIVE KEY; duplicate WRITE gives
22 and INVALID KEY) and `pb6752-idx-write-rewrite-status` (prime-key duplicate gives 22) in the 1985 WRITE folders, each at 85;
control `pb6752-seq-status-refused` refused at 2002, 2014 and 2023 with COBOL1757. The design doc paragraph on contained
programs and global files names the added case.

**Tests.** The six pb6752 conformance tests pass; the Conformance filter over the global/PB4454/PB3766/PB5628 family passed
342 of 342; the Unit filter over FileClauseOperandDrift, Global and PlaceTable passed 93 of 93.

