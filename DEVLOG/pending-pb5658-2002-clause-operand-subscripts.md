## COBOL-2002 admits a subscript on LINAGE, OCCURS DEPENDING ON, PADDING CHARACTER and SAME AS operands

kb/Work PB5658, under the PB6984 determination (D-CLAUSE-SUBSCRIPT): at COBOL-2002 a data-name-n is "User-defined word, including
qualification and subscription if needed" (§2002:5.1.3), and four clauses print no rule refusing one, saying only that their
data-names "may be qualified".

**Re-probe (base 170bd5413b, `--std 2002`).** `LINAGE IS LN (2)`, `PADDING CHARACTER IS PC (2)`, `OCCURS 1 TO 5 DEPENDING ON CNT (2)` and
the report group's `OCCURS ... DEPENDING ON CNT (2)` were refused with COBOL2024; `SAME AS TA (2)` was a parse error (COBOL0001); the
table SORT's `KEY TK (1)` was refused with a 2023 citation at 2002.

**Fix.** Four rows of `SubscriptedClauseOperand` (`Linage`, `OccursDependingOn`, `PaddingCharacter`, `SameAs`), each admitted at 2002
and refused at 2014 and 2023 by its own rule. Each caller captures through `DataBinder.ClauseDataNameSubscripted` and screens the
occurrence with `DataBinder.ScreenClauseOperandOccurrence` (moved from `FileControlBinder` so the data division, the report section
and the type expansion ask the same screen). The subscripts travel to the one place that reads the operand: `PlaceTable.OccurrenceOf`
for LINAGE and the report count; `PlaceBuilder.ResolveDepending`, now the one place of a data-division OCCURS DEPENDING ON object, for
the occurrence counts, the record wrap, the READ length, the frozen sending extent and the strong group comparison; the
external-file identity for LINAGE and PADDING; and the repository record (`OccursRecord.DependingSubscripts`, the
`OccursDependingSubscripts` attribute field). `DependingAdmission` judges a subscripted object by the subscripts it is written with
(`UnselectedTableElement`), and SR18's range check reads the selected occurrence's offset. A record published with a subscripted
object takes the whole-area form. The SAME AS grammar takes the shared `dataReference`; `TypeExpansion.ExpandSameAsEntry` screens the
occurrence and asks SR1's OCCURS-subject refusal only where the row refuses. The table SORT's key data-name stays refused at 2002 as
a WiseOwl COBOL reading of §2002:14.8.36.3 GR18 (recorded in D-CLAUSE-SUBSCRIPT; it departs from PB6984's table, so it waits on a
decision), and its message now cites each edition's own rule.

**Goldens.** `pb5658_linage_subscripted`, `pb5658_padding_subscripted`, `pb5658_odo_subscripted`, `pb5658_report_odo_subscripted` and
`pb5658_same_as_subscripted` (accepted at 2002, outputs from the cited rules); refusals at 85, 2014 and 2023 for each arm; 2002
refusals for an out-of-range literal (COBOL7355), a data-name subscript (COBOL7354), an unsubscripted SAME AS table element (COBOL2270)
and the SORT table key (COBOL2024). The first runs found two expectations of mine wrong: STEP 2 prints `* * *`, and PADDING
CHARACTER changes no input-output here (docs/FILES_DESIGN.md), so that golden proves translation only.

**Rows.** FMT-13.18.49.2 and 2002-FMT-13.16.47.1 keep CONFORMS with their code-location moved from `SameAsTargetName` to
`SameAsTarget` and `SubscriptedClauseOperand.SameAs` (record_verdicts batches, the old symbol retired; GAP 0 → 0 and 2553 → 2553).
The preflight's first run was RED on three drift classes this change owed: the binder member readers list (the moved screen and its
new readers), the grammar name-slot label (`refDataReference1`) and those two code-locations. PB5658 stays open for the SORT table key decision and the SEND / RECEIVE and record-key-name operands
(addendum `kb/Work/PB5658/2026-12-10-2002-operands-landed.md`).
