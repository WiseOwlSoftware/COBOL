## A FORMAT file with no record description entry formats the entry of each READ INTO and WRITE FROM operand (PB5578)

ISO/IEC 1989:2002 §2002:13.16.22.3 GR2 c: a file whose description entry has a FORMAT clause and no record description entry formats, for a READ, the data description entry of the INTO identifier and, for a WRITE or
REWRITE, that of the FROM identifier or the implicit entry of its literal. The compiler refused such a file (COBOL7344, "no record description entry"). Re-probe before the change: that refusal; after, the new golden
`format_record_less_operand_entry_2002` runs at `--std 2002` and prints the four derived lines (subordinate group, elementary binary item, alphanumeric literal and national literal, each read back through its own entry).

**Mechanism.** `SequentialIoBinder.NameFormatEntry` records each statement operand's item on `FileModel.StatementFormatEntries` (one entry per distinct item) and refuses an operand with no plan (COBOL7344); the
statement carries its index (`BoundRead.FormatEntry`, `BoundWrite.FormatEntry`, `BoundRewrite.FormatEntry`). The registration is `RecordFormat.ByStatementOperand` over one `RecordPlan` per entry, with no selector.
`RecordPlans.Of` measures an entry's offsets from its own first byte (`RecordOffsets.OffsetInEntry`, `RecordPlans.Within`), so an item beneath a record, a table element and an elementary item are entries; the
OCCURS DEPENDING ON guards are relative the same way. A WRITE or REWRITE passes the index as `namedEntry`; a READ names its entry through the new `CobolFile.NameReadEntry` before it reads (`ReadShared` is
pinned by `runtime-member-names.txt`, which gained the two new entries and moved none). `RecordFormat.ToInternal` takes the named entry like `ToExternal`.

**Still refused by name (COBOL7344), recorded in docs/conformance/5/A.4.8.md:** a reference-modified operand, and a SORT or MERGE transfer of such a file (the transfer reads and writes no operand).

**Goldens.** Accepted: `format_record_less_operand_entry_2002` (2002 rules) and `format_record_less_operand_entry` (2014 and 2023). Refused: `format_record_less_reference_modified_operand`, `format_record_less_sort_transfer`
(2002, 2014, 2023). The retired `format_file_without_record_description_unsupported` witnessed the old refusal. Unit: `RecordFormatTests.ByStatementOperand_...`. Rows: `2002-GR-13.16.22.3-2` and `GR-13.18.24.4-2`
re-verdicted CONFORMS; PB5578 lands.
