## Entry 4615 — 2026-12-10 04:24 PST — Wave 20262435 group B: one diagnostic per refused float literal, edition-true intrinsic citations, the 2014 algebraic range rule, FLAG-14 through TYPE, 1985 REVERSED of a line file, two re-verdicts; An undefined-name diagnostic prints the word as written at 2002 (PB6176, part)

### Wave 20262435 group B: one diagnostic per refused float literal, edition-true intrinsic citations, the 2014 algebraic range rule, FLAG-14 through TYPE, 1985 REVERSED of a line file, two re-verdicts

Nine notes of group B, each re-probed on this branch's build before any edit.

- **PB6599.** A floating-point literal refused for its form also drew the range diagnostic (two COBOL1661 per literal in p6467c). `SpecialNamesBinder.FloatingFormIssue` is now the one form test; `ExpressionBinder.CheckLiteral` and `ValueLiteralScreen` check the range only when the form passes. Test: `DiagnosticPositionTests.ALiteralRefusedForItsForm_IsRefusedOnce`.
- **PB6632.** `IntrinsicCitations.DomainRule` cited the 2023 argument rule at 2002 and 2014. It now cites each edition's own rule through `OfEdition`, and the new Theory `IntrinsicArgumentDomainDriftTests.EveryDomainRule_CitesTheRuleOfTheEditionInForce` pins it for 2002 and 2014.
- **PB6584.** When the kept file was deleted outside the run unit, a sequential reopen left the old handle in place. `RetireWhatWasKeptOfAnotherFile` now releases it when the path is absent. The new unit test witnesses this only on Linux; Windows refuses the delete. With the fix disabled, the test still passed on Windows, which confirms it returns early there.
- **PB6585 (adjudication).** Creating a keyed store on a full medium answers '30', as for every keyed WRITE. '24' is the host file-size limit and '34' is the sequential boundary. This is documented at `KeyedConnector.CreateTheFileAgain`.
- **PB6399.** A float-edited argument of HIGHEST-/LOWEST-ALGEBRAIC is screened against the arithmetic range only from 2014 (§2014:15.39.3 RV1). This is the new behaviour `algebraic-argument-in-arithmetic-range` (VCR 7.142). At 2002 the program runs and prints H=+9.99E+999 and L=-9.99E+999.
  - Golden: `pb6399-algebraic-float-edited-no-range-rule-2002`.
  - `pb66-algebraic-float-edited-range` is now refused only at 2014 and 2023.
- **PB6715.** FLAG-14 k, g, l and j now read the description a TYPE clause stands for (`DescriptionDemand.ItemOf`).
  - Golden: `7.3.15-FLAG-14/pb6715-flag14-type-value-zero` (warns VALUE-ZERO).
- **PB6965.** At 1985, OPEN INPUT REVERSED of a line-delimited sequential file was refused with I-O status '30'. It is now admitted, and REVERSED is ignored with warning COBOL0903, per the determination `docs/conformance/3/D-REVERSED-LINE-DELIMITED-85.md`. `RecordCodec.PositionsByOrdinal` is false for the line codec.
  - Golden: `pb6965-reversed-line-delimited-85`.
  - Row 1985-GR-VII.2.8.4-3 gains the witness.
- **PB5642 (already fixed by afb9ce4d41).** Both repros are refused COBOL0805 at 2002.
  - New MULTIPLY golden.
  - 2002-SR-14.8.25.2-4 and 2002-GR-14.8.25.3-4 recorded CONFORMS.
- **PB5760 retired.** The note left out §2002:14.8.36.3 GR16. Because a RESUME is not normal completion (§2002:14.5.12.1.1), the observed `DECL EC-SORT-MERGE-RELEASE / END` is the conforming output.
  - Golden: `pb5760-release-resume-ends-sort`.
  - 2002-GR-13.16.41.3-14 recorded CONFORMS.

Not started, left open: PB6038, PB6176, PB6070, PB5578, and the citation sweep PB5922, PB6118 and PB6488.

Batches: `E:\COBOL-coord\scratch\w20262435b\batch-2002.json` (2002 GAP 2558 → 2555) and `batch-1985.json` (a KEPT row's witness).

Preflight found three red classes. Each is fixed in this change.

- `RecordDelimiterClauseTests` pinned the old refusal. It is now `LineSequentialByDelimiter_At85_AdmitsReversed`. `docs/FILES_DESIGN.md` and `DOC-A.1-150` are corrected to match.
- `binder-member-readers.json` now lists `FlagConformancePass` as a reader of `DataBinder.Demand`. This is a decision: FLAG-14 needs the entry-to-item map, and that map is published nowhere else. The file also lists the new `SpecialNamesBinder.FloatingFormIssue` with its two readers.
- The two-arm Cite baseline was lowered from 680 to 679, because PB6632 removed one two-arm call.

### An undefined-name diagnostic prints the word as written at 2002 (PB6176, part)

Re-probe: `--std 2002`, `01 A<U+10A0>B` and `DISPLAY Z<U+10A0>B` gave COBOL1639 with the written word in the first quote and the private-use stand-in (`CobolNames.EditionSpelling`'s `Reserved` character) in "gives the name '...'".

Fix: `NameResolution.ReportUnidentified` prints the head and qualifiers from their tokens (`WrittenSource.Of`), and `DataBinder.Spelled` reads each child through `CobolWordRule.WrittenText`. The comparison keys are untouched. Test: `UndefinedNameWrittenTextTests` (2002, 2014, 2023), 3 passed. The design text in `DESIGN-frontend-grammar.md` names what still shows the stand-in: a data-division clause operand (`WrittenDataName`), the listing's data map and cross-reference. PB6176 stays open for those.

This wave also replays the nine commits of w20262435b (PB6599, PB6632, PB6584, PB6585, PB6399, PB6715, PB6965, PB5642, PB5760) onto main; two conflicts (`IntrinsicBinder`, `IntrinsicCitations`) were resolved by keeping main's `BoundFailure.Refused` and the branch's per-edition citations. Not started: PB5578, PB6038, PB6070 and the PB5922/PB6118/PB6488 citation sweep.

