# PB5658: the 2002 operands the PB6984 table admits (2026-12-10, wave 20262448 group A)

**Landed on this branch.** Four rows of `SubscriptedClauseOperand`, each admitted at COBOL-2002 and refused at COBOL-2014 and
COBOL-2023 by its own rule: `Linage` (§2002:13.16.32.2 SR1), `OccursDependingOn` (§2002:13.16.36.2 SR2, the data division's and the
report section's), `PaddingCharacter` (§2002:12.3.4.10.2 SR2) and `SameAs` (§2002:13.16.47.2 SR1). Each caller captures through
`DataBinder.ClauseDataNameSubscripted`, screens the occurrence with `DataBinder.ScreenClauseOperandOccurrence` (COBOL2270, COBOL2096,
COBOL2097, COBOL7354, COBOL7355), and carries its subscripts to the one place that reads it: `PlaceTable.OccurrenceOf` for LINAGE and
the report count, `PlaceBuilder.ResolveDepending` for every reader of a data-division OCCURS DEPENDING ON object, the external-file
identity for LINAGE and PADDING, and the repository record (`OccursRecord.DependingSubscripts`) for a published table. The SAME AS
grammar takes the shared `dataReference`. Witnesses: the `pb5658_*` cases under `conformance-suite/cases/`.

**Departed from the PB6984 table: the table SORT's key data-names at COBOL-2002.** PB6984's table lists them as admitted (no 2002
rule refuses a subscript). This branch keeps them refused at 2002, recorded in `docs/conformance/3/D-CLAUSE-SUBSCRIPT.md`: the key
data-name names the key data item of every table element ("the table element containing the key data item with the lower value
has the lower occurrence number", §2002:14.8.36.3 GR18), and the integer-literal subscript D-CLAUSE-SUBSCRIPT requires would name
the key data item of one element, a key no ordering of the elements can use. Before this branch the 2002 refusal cited the 2023
rule; it now states its own reading. Refusing source PB6984 calls legal is debt only a decision note takes (CLAUDE.md rule 3),
so the report asks the orchestrator for one: confirm the refusal, or say what a subscripted 2002 table key means.

**Still open here.** That decision, and two operands PB6984 did not read against its default: the SEND / RECEIVE operands
(`MessagingBinder.ScreenName`, which refuses every subscript) and the record-key-name (`KeyedIoBinder.RecordKeyNameOf`).
`inventory_rows` stay claimed: the FD and SD format rows cover clauses this branch did not read.
