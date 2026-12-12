**2026-12-11, wave 20262468 group A: a FORMAT file with no record description entry formats the entry of each READ INTO and WRITE FROM operand; row `2002-GR-13.16.22.3-2` closes and the note lands.**

Re-probe (the build of this tree before the change, the retired golden `format_file_without_record_description_unsupported`): COBOL7344, "has a FORMAT clause and no record description entry". After: `python scripts/orchestrator/run_probe.py --std 2002` of the new golden prints `GROUP RESTORED`, `ELEMENTARY RESTORED`, `LITERAL RESTORED`, `NATIONAL LITERAL RESTORED`.

**Spec.** §2002:13.16.22.3 GR2 c (checked with `cite.py`): with no record description entry the entry selected is, for a READ, the data description entry of the INTO identifier (1), for a WRITE or REWRITE
the FROM identifier's (2) or, for a literal, an implicit entry that describes it (3); GR3 formats the elementary entries of the selected entry and GR11 restores them. The literal forms reachable are the alphanumeric,
boolean and national ones: the FILE phrase's SR7 b bars a numeric literal (so GR2 c3 d and e have no program), and a record-less file is written only through the FILE phrase (no record-name-1 exists).

**Mechanism.** `SequentialIoBinder.NameFormatEntry` records each statement operand's item on `FileModel.StatementFormatEntries` and refuses an operand `RecordPlans.UnplannableReason` has no plan for (COBOL7344);
the statement carries the index (`FormatEntry` on `BoundRead`, `BoundWrite`, `BoundRewrite`). `RecordPlans.Of` now measures offsets from the entry's own first byte (`RecordOffsets.OffsetInEntry`), so an item
beneath a record, an element of a table and an elementary item are entries. The registration is `RecordFormat.ByStatementOperand` over one plan per entry (no selector); a WRITE or REWRITE passes its index as
`namedEntry`; a READ calls `CobolFile.NameReadEntry` first (`ReadShared`'s signature is pinned by the member-name catalogue, so it gained no parameter). `ResolveRecordFormatPass` no longer refuses the file.

**Debt kept, recorded (CLAUDE.md rule 3), COBOL7344 by name, docs/conformance/5/A.4.8.md "Not provided":** an operand holding an OCCURS DEPENDING ON table whose count is outside its entry, for a GLOBAL file (the
file's one registration reads the count and cannot reach another program's item), a reference-modified operand (a part of an entry, of a length a run-time operand may decide), and a SORT or
MERGE USING or GIVING transfer of such a file (it reads and writes no operand, so no entry is named: `SortMergePhraseBinder.ScreenTransferRecordSizes`). A successor that needs either lifts its refusal and adds
the arm: the reference-modified operand with constant bounds is an alphanumeric item of that length.
