## Entry 4242 — 2026-12-01 11:24 PST — Filed 21 kb/Work notes and 3 addenda from the leads of 17 landed branches (enqueue clerk, 2026-12-01)

The enqueue unit's step 5 read the leads of the reports of 17 branches that landed (trains 20261130T192356Z to
20261201T171335Z and the PB6558 and PB6560 branches). One note per mechanism; a lead of an existing mechanism went beside it.

**New notes (PB6615 to PB6635).**
- Compiler: PB6615 (INITIALIZE of an unsubscripted `OCCURS DYNAMIC` element compiles, under_rejects, adjudication owed against
  §2023:8.4.2.3.3 SR5), PB6618 (a not-carried repository build reported as REPO-4 malformed), PB6626 (`ReportedFault` never reset;
  probe owed), PB6627 (a hand-written token walk PB6241 missed), PB6632 (the domain screen cites the 2023 rule at 2002 and 2014),
  PB6633 (a shared B-tree node's arrays are mutable).
- Architecture and design: PB6629 (the last Collation to Cldr edge), PB6630 (decision: the `COBOL_<SWITCH-NAME>` prefix, DOC-A.1-191),
  PB6631 (`Result.Errors/Warnings` string views), PB6634 (the compared-as-text list written three times).
- Tests and docs: PB6616 (`OemConsoleCli.Run` reads the output file before its holder is gone), PB6617 (a comment names a
  drift test that does not exist), PB6619 (PB6296's re-locate pinned by a source grep), PB6621 (DEVLOG 4223 describes a fix the
  merge replaced), PB6625 (the survey paragraph a rename made false), PB6628 (four inventory notes name the old locale variables).
- Orchestrator and tooling: PB6620 (`code_read_landing.py` has no pure-move path), PB6622 (the `wake` probe takes the driver
  lock), PB6623 (a train reviewer gets no spec), PB6624 (the retired `WAVE_FINDINGS` name arm), PB6635 (the targeted filter misses
  `AnalyzedProfileMembersDriftTests`).

**Addenda.** PB6103 (the Linux selftests red, now PB6548 and PB6470 too), PB5977 (`RuntimeApi.cs` unreadable, PB6442 and
PB6453), PB6502 (the `ParseErrorDiagnoses` extraction blocked by eight stored reads).

**Not filed.** Leads that were already notes: the stale points record (PB6565), the `--check` help overstating (PB6566), the
PB6267 split and the PB5970 addendum. Ids PB6636 to PB6638 are unused.

