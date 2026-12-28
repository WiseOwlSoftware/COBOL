**2026-12-11, branch review round 1 of `train-20261212T021735Z` (findings R1-1, R1-2): a record-less FORMAT file's statement names its operand entry by the key of its plan, and the record-less READ's exception paths are witnessed.**

**R1-1 (EXTERNAL).** The statement named its entry by its index in its own program's `FileModel.StatementFormatEntries`, and each program's registration replaced the connector's
`RecordFormat`. An EXTERNAL file's connector is one for the run unit (§2023:13.18.22.4 GR4a; §2002:13.16.22.3 GR12 lets every description of it have no record description entry),
so after a CALL the caller formatted with the callee's list: the reviewer's probe wrote A by B's plan and the READ threw `IndexOutOfRangeException`. Now the key of an entry is a
digest of what its plan translates (`FileRegistrationEmitter.OperandEntryKey`: width, each step's kind, place, numeric profile, bits and guard, national or not; a plan that reads a
data item outside the entry also names its program's type), every READ, WRITE and REWRITE names it just before it executes (`CobolFile.NameOperandEntry`), the governed statement
clears it when it ends (`FileRegistry.GovernedScope`), and `FileRegistry.RegisterRecordFormat` adds each program's operand plans to the ones held (`RecordFormat.AdoptOperandPlans`).
A key no program registered throws a named `InvalidOperationException` (a compiler defect, never an index past another list). Witness:
`conformance:cases/13.16.22@2002-FORMAT-CLAUSE/format_record_less_external_operand_entry_2002`; unit `RecordFormatTests.ByStatementOperand_AnotherProgramsRegistration_AddsItsPlans_AndKeepsEveryPlanHeld`.

**R1-2 (exception paths).** `format_record_less_read_at_end_2002`: NOT AT END, AT END with the phrase (10, the USE procedure not run, §2002:14.8.29.3 GR21b), the next READ with
no phrase (46 through the USE procedure, §2002:9.1.12.6 GR6b), and an empty file with no USE procedure (10, §2002:14.8.29.3 GR21d). `format_record_less_status_44_and_30` (Wise Owl): 44 for a
record whose formatted length exceeds the RECORD VARYING bound (§2002:14.8.47.3 GR14) and 30 for a record that is no value of the INTO entry, both through a USE procedure.

**Sibling (pre-existing on main, not fixed here).** The record-description arm has the same replace-on-register mechanism: an EXTERNAL FORMAT file whose programs describe
records of the same size with different items (legal: §2002:13.16.20.3 GR4 asks only the same size and VALUE clauses) formats every program's records with the plans of the
program that registered last. Probe: `E:\COBOL-coord\scratch\findings-train-20261212T021735Z\probes\extrec2.cob`, `--std 2002`: EXR1's `01 R1 PIC S9(4) COMP` holding -1234
is written as the raw bytes `fb2e` (EXR2's `01 R2 PIC XX` plan), not the numeric text. Code site: `src/WiseOwl.Cobol.Runtime/IO/FileRegistry.cs:1374` (`RegisterRecordFormat`)
and `src/WiseOwl.Cobol.Lowering/Verbs/FileRegistrationEmitter.cs:214` (`EmitRecordFormatRegistration`): the whole format, its SELECT WHEN selector over the program's record
area included, has to be the executing program's.
