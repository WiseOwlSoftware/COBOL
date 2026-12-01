## Entry 4151 — 2026-11-29 16:13 PST — PB6474: the file control key-rule table is one file per type, and its editions are a window column, not a switch

Wave 20262205 group E ran the Extract note PB6474 (an R2 finding of the PB1754 architecture review): `FileControlKeyRules.cs`
was 1,258 lines holding eight types and five jobs, and chose its rows per edition with a `DialectLevel` switch over three derived
arrays plus an inline 1985 sort-merge branch in `Screen`. The note was written against 9e65164eb; the re-read at 4636626489 found
the same shape, so nothing was discharged.

**What moved.** The seven row and operand types (`FileKeyRole`, `FileKinds`, `FileKeyOperand`, `FileFormats`, `EntryClause`,
`RequiredClause`, `FileControlKeyRule`) went to their own files by line range, with their bodies unchanged. The operand materializer
(`Operands`, `SourceOperands`) is `FileKeyOperands`. Two inventory rows named `FileControlKeyRules.cs#SourceOperands`
(SR-12.4.5.12.3-4 and 2002-SR-12.3.4.12.2-4). Both were re-sited by record_verdicts batches: one row changed per batch, GAP 0 -> 0
at 2023 and 1127 -> 1127 at 2002.

**One edition mechanism.** Each row now carries an `EditionWindow`, the window type kb/Work PB2620 introduced, and the default
window is every edition. `Rules1985`, `Rules2002` and `Rules2014` each set their edition's window once. The three 2023 OCCURS
bans are windowed to 2023, because 2002 prints no such ban and 2014 prints "shall not be subscripted". The four 2023 sort-merge
sentences are windowed from 2002, because the 1985 sort-merge entry is not Format 4. `RulesFor` is now one filter: the rows
whose window holds the edition, minus the 2023 rows that a held row restates (`Replaces`). It is computed once per edition. The
switch, `Rules85`/`Rules02`/`Rules14` and `Absent2002` are deleted, and so are this file's two entries in
`InlineEditionComparisonDriftTests`. The 1985 SELECT-and-ASSIGN-only rule (§1985:XI.2.3.3 SR2) is the row `1985-SR-XI.2.3.3-2`.
It runs over a new role, `FileKeyRole.ClauseBeyondAssign`, and `Screen` screens that role first, so diagnostics come out in the
same order as before. The drift tests now read the tables directly, and the six `Catalog` accessors are deleted. A new test,
`AtEveryEdition_TheRowsInForceAreWindowedAndEachAbsentRuleIsAnswered`, checks the windows against the restatements. A mutation
that moved one OCCURS row's window down to 2002 turned `TheRowsAbsentAt2002_…` red.

**Not moved.** `Screen` and the format table stay in `FileControlKeyRules.cs`. Fifteen stored 1985 code reads name
`#Screen` or `#EntryClauses`, and `code_read_landing.py` refuses a move until each read is redone by a reader and a refuter.
The `FileEntryFormats` and `FileControlKeyScreen` targets go to a follow-on note with those re-reads.

**Neutrality and tests.** `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline 4636626489a0, new 1efe0c5a0324) ===`. Unit
drift tests `Passed! - Failed: 0, Passed: 30619`; RepoDrift `Passed! - Failed: 0, Passed: 264`; Conformance file-control filters
`Passed! - Failed: 0, Passed: 32` and `Passed! - Failed: 0, Passed: 196`.

