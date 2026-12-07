## 1985 refusals name the 1985 rule: COMPUTE of a non-numeric literal, STRING integer rule number, INSPECT function-identifier, national class mix

Four refusals at `--std 85` were right to refuse and named the wrong rule (kb/Work PB6851). Re-probed on this tree before the fix.

1. `COMPUTE A = "5"` (also `SPACE`, `ALL "1"`) took the grammar's `booleanExpression` arm and was refused COBOL1511 citing §2023:8.8.2. 1985 has no boolean COMPUTE. `ArithmeticBinder.BindComputeBoolean` now reads a sole nonnumeric-literal right side below COBOL-2002 through `ExpressionBinder.ComputeSoleLiteralOperand` (the former `ComputeZeroOperand`, renamed with its one other caller; `ComputeFormats.SoleNonNumericLiteral` is the shared parse-tree test, `SoleFigurativeZero` is now its ZERO case). The refusal is COBOL0844 citing §1985:VI.6.2.1.
2. COBOL1651 wrote `SR8` in its words beside the §1985:VI.6.25.3 SR6 citation. The label is now chosen with the edition (`RuleLabel`): SR6 at 85, SR8 from 2002 on.
3. COBOL1632 spelled the function `FUNCTIONWHEN-COMPILED` (`GetText()` joins tokens; now `WrittenSource.Of`) and cited 2023's INSPECT rules at 85; it cites §1985:VI.6.18.4 GR6 (REPLACING) and GR18 (CONVERTING, the lineage's chain) at 85. §2023:14.9.22.4 GR7 has no chain in the lineage (recorded NEW), so GR6 is written by hand and was checked with cite.py.
4. COBOL2306 (and its UNSTRING SR3 / INSPECT SR4 siblings, one predicate `AllOrNothingClass.Violated`) cited 2023 at 85. National and boolean classes begin in 2002 and the N literal / PIC N / BIT item is already refused at its own gate (COBOL0900), so the predicate now takes the edition and finds no mix below 2002.

Sibling sweep: grep of hand-written `SR<n>`/`GR<n>` words and `§2023` texts in Binding; the sign-condition operand message (`ConditionBinder`) cited §2023:8.8.4.7.3 at every edition, now §1985:VI.6.3.1.5 at 85. The other hits are already edition-chosen (`Cite`) or reach only 2002+ constructs.

Tests: `Refusal1985CitationTests` (12, four refusals plus the sign condition at 85, 2023 controls unchanged) passed; Conformance filtered run 13824 passed, Unit filtered run 31385 passed, 0 failed. No new diagnostic codes.
