## PB6114, PB6207: a section header after MOVE CORR reports the missing period, and `IF N > 1 AND .` names what it lacks

Two wording defects of the parser's error strategy, one root file pair.

**PB6114.** Hint 0c' (PB6096) read the word after a completed MOVE/ADD/SUBTRACT CORRESPONDING as a second receiver. Re-probe at 2023: `MOVE CORR G1 TO G2` then
`S2 SECTION.` gave COBOL2269 at every edition. The hint now also yields to `OffendingPosition.WritesAHeader` (the PB4706/PB4770/PB4845 exclusion), so the missing period
is reported as COBOL0307. The sibling readers of a completed statement (`SearchFormatShapeMessage`, `MnemonicSuffixMessage`) fire only on keyword tokens (WHEN, END-SEARCH, '(', OF, IN), so none can take a header word.
Golden `pb6114-move-corr-then-section-header` (refused at 85, 2002, 2014, 2023).

**PB6207.** Re-probe: `IF N > 1 AND .` gave the bare COBOL0001. After AND/OR the abbreviated combined condition (§2023:8.8.4.12.1) admits an operand and a relational operator;
the symbol test of `AdmittedKinds.Refusal` read the operators as a sign that an operand was complete. The operator tokens (FIRST of `comparisonOperator`) are now removed from the operand set
where the period stands in an operand list and the position also admits a user-defined word, and "a relational operator" joins the alternatives named. After a completed operand (`IF N.`)
no word is admitted, so that case is unchanged. Golden `pb6207-if-and-no-operand` (all four editions, COBOL5506). At 1985 `AND.` with no space is COBOL7672 first, so the golden writes `AND .`.

Targeted tests: ConformanceSuite refusals filter 12583 passed 0 failed; unit ParseRecovery/WrittenKindRefusal/CobolWordsDrift/TokenSpanDrift/EditionReadDrift/DiagnosticRegistryDrift 445 passed; ReservedWordPosition 199 passed;
`generate.py --check` GREEN; `work.py check` clean. Self-review: one mechanism per fix, no new code, a derived token set rather than a hand list.
