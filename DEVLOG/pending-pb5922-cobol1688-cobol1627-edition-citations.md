## PB5922: COBOL1688 and COBOL1627 cite the rule of the edition in force at 2002 and 2014

Two messages printed a later edition's citation inside an otherwise correct message.

**COBOL1688 (BY CONTENT, rule 2 d, "the same as for a MOVE statement").** `ActivationClauses.MoveViolation` wrote
`§2023:14.9.25.3 SR1`, `SR2 / §2023:8.5.3.3` and `SR9` literally and passed `MoveCitations.Iso2023` and `ConformanceClauses.Iso2023`
to the Table 16 and variable-length helpers, so a 2002 or 2014 refusal named the 2023 MOVE rules. Re-probe on the base tree: a POINTER passed
BY CONTENT to a PIC X(8) formal of a prototype refused at `--std 2002` with `(ISO §2023:14.9.25.3 SR1) (ISO §2002:14.7.1.2.2 rule 2 d) ...`.
Fix at the one table the conformance reasons already cite from: `ConformanceClauses` gains `Move` (a `MoveCitations`), `MoveClass`,
`MoveStrongType` and `MoveVariableLength` for each edition, and `MoveCitations` gains `Iso2002` (§2002:14.8.24.2, Table 17 inside SR8) and
`Iso2014` (§2014:14.9.24.2, SR10 and Table 17); `MoveViolation` takes the edition's table. The run-time verdict-only asker
(`ActivationMatch.ReturningMatches`) passes `Iso2023`, which shows nothing. `MoveTable16.CitationsOf` returns the same
edition table from COBOL-2002 on, so the MOVE statement's own refusals (COBOL0819 and the INVOKE twin COBOL0828) cite §2002:14.8.24.2 and
§2014:14.9.24.2 too: one table, no second copy. A variable-length group has no COBOL-2002 rule, so a 2002 reason cites the edition that
introduced it (§2014:8.5.1.9, §2014:14.9.24.2 SR9), the design `ConformanceClauses` already states; it is left as it was.

**COBOL1627 (an integer or numeric function where an unsigned integer is required).** `IntrinsicArgumentRules.UnsignedIntegerViolation`
wrote `ISO §2023:8.4.3.2.3 SR11` / `SR12` literally. It now takes the edition and cites `IntrinsicCitations.NumericFunctionAsInteger` (existing:
§2002:8.4.2.2.2 SR9, §2014:8.4.2.2.2 SR11) and the new `IntrinsicCitations.IntegerFunctionAsUnsigned` (§2002:8.4.2.2.2 SR10, §2014:8.4.2.2.2 SR12;
COBOL-85 states no such rule, so it names the 2023 rule with the edition gate's phrase). Its three callers pass `ctx.Edition.Edition`.

**Sweep.** A scan of every refusal golden of COBOL1688 and COBOL1627 (201 and 38 files) compiled at 2002 and 2014: after the fix the only later-edition
citation left in either message is the variable-length-group rule above. `FunctionUsageReason` (STRING and INSPECT, not COBOL1627) still writes
§2023:15.2; it is another descriptor's message.

**Goldens.** `pb5922-call-content-pointer-move-rule-2002` / `-2014` (COBOL1688, expect `§2002:14.8.24.2 SR1` / `§2014:14.9.24.2 SR1`) and
`pb5922-concat-integer-function-unsigned-2002` / `-2014` (COBOL1627, expect `§2002:8.4.2.2.2 SR10` / `§2014:8.4.2.2.2 SR12`), each refused
at its own edition; every locator passed `cite.py --check`. Three older refusal goldens (`pb3101-content-space-into-boolean`,
`pb3101-content-zero-into-alphabetic`, `pb3605-content-space-into-numeric-edited`) expected the `(ISO §2023:14.9.25.3 SRn)` tail at 2002 and 2014; their
`expect` now stops before it, and `ConformanceClausesEditionTests` pins every designator per edition (`TheTable_NumbersTheMoveRulesAsEachEditionPrintsThem`
and three new cross-reference arms). `ZeroLengthLiteralMoveTests` expects `§2014:14.9.24.2 SR5` at 2014.

**Not done (PB6488 S7).** COBOL1560 and COBOL1707 (the screen module), and the EC-REPORT-INACTIVE run-time text, as the retry directive says.

Targeted tests: Unit assembly whole, 46212 passed, 0 failed; Conformance `WiseOwlRefusal_*` and the MOVE and intrinsic classes, 13554 passed, 0 failed.
