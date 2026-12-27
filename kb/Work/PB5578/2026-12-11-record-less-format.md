**2026-12-11, wave 20262468 group A: a FORMAT file with no record description entry formats the entry of each READ INTO and WRITE FROM operand; row `2002-GR-13.16.22.3-2` closes and the note lands.**

Re-probe (the build of this tree before the change, the retired golden `format_file_without_record_description_unsupported`): COBOL7344, "has a FORMAT clause and no record description entry". After: `python scripts/orchestrator/run_probe.py --std 2002` of the new golden prints `GROUP RESTORED`, `ELEMENTARY RESTORED`, `LITERAL RESTORED`, `NATIONAL LITERAL RESTORED`.

**Spec.** §2002:13.16.22.3 GR2 c (checked with `cite.py`): with no record description entry the entry selected is, for a READ, the data description entry of the INTO identifier (1), for a WRITE or REWRITE
the FROM identifier's (2) or, for a literal, an implicit entry that describes it (3); GR3 formats the elementary entries of the selected entry and GR11 restores them. The literal forms reachable are the alphanumeric,
boolean and national ones: the FILE phrase's SR7 b bars a numeric literal (so GR2 c3 d and e have no program), and a record-less file is written only through the FILE phrase (no record-name-1 exists).

**Mechanism.** `SequentialIoBinder.NameFormatEntry` records each statement operand's item on `FileModel.StatementFormatEntries`;
the statement carries the index (`FormatEntry` on `BoundRead`, `BoundWrite`, `BoundRewrite`). `RecordPlans.Of` now measures offsets from the entry's own first byte (`RecordOffsets.OffsetInEntry`), so an item
beneath a record, an element of a table and an elementary item are entries. The registration is `RecordFormat.ByStatementOperand` over one plan per entry (no selector); a WRITE or REWRITE passes its index as
`namedEntry`; a READ calls `CobolFile.NameReadEntry` first (`ReadShared`'s signature is pinned by the member-name catalogue, so it gained no parameter). `ResolveRecordFormatPass` no longer refuses the file.

**Kept refusal, COBOL7344 (docs/conformance/5/A.4.8.md):** a SORT or MERGE USING or GIVING transfer of such a file, whose implicit READ and WRITE have no operand for GR2 c to select the entry of (PB7019).
