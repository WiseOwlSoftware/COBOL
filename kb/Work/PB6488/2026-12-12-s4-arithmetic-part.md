# PB6488: slice S4, part one (the arithmetic verbs and the shared resultant screen) is done (2026-12-12, account 1)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. The note stays open: the rest of S4 (Binding/Procedure, about 93
two-arm calls: `ExpressionBinder.cs` 13, `SequentialIoBinder.cs` 11, `KeyedIoBinder.cs` 9, `CallBinder.cs` 7 and the files of 1 to 5) and S5 to S7
have not started.

**Count.** `TwoArmCiteRatchetDriftTests.Baseline` 428 to **409**: the 18 two-arm calls of `ArithmeticBinder.cs` carry their 2002 and 2014 arms,
and `EditionRule.In` (one call) passes all four.

**`EditionRule` takes every edition (the shared resultant screen).** `EditionRule(In1985, InLater, In2002, In2014)`: all four arms are required, so
the 16 statement sites that hand a rule to `ExpressionBinder.Receivers`/`ScreenResultant` (ADD, SUBTRACT, MULTIPLY, DIVIDE, COMPUTE) and the three
report-writer CONTROL/TYPE/SUM RESET operand screens name each edition's own rule. Before this change COBOL1675 cited `§2023:14.9.2.3 SR2` at
`--std 2002`; now `§2002:14.8.2.2 SR2` (probe output in the S4 report, all five verbs at 2002, 2014 and 2023).

**Clause maps (each locator checked with `scripts/spec/cite.py --check` in its own edition).**
- General formats: the 2023 clause 14.9.N.2 is the 2014 clause 14.9.M.1 and the 2002 clause 14.8.M.1; ADD N=2 M=2, SUBTRACT 44/40, MULTIPLY 26/25,
  DIVIDE 12/11, COMPUTE 8/7 (for ADD: `§2023:14.9.2.2`, `§2014:14.9.2.1`, `§2002:14.8.2.1`).
  The format numbers agree in every edition. In 2002 and 2014 ADD Format 2's TO is not underlined either, so the word stays "optional word".
- Syntax rules: the 2023 rule 14.9.N.3 SRk is the 2014 rule 14.9.M.2 SRk and the 2002 rule 14.8.M.2 SRk; k agrees for every rule this file cites
  (for ADD: `§2023:14.9.2.3 SR2`, `§2014:14.9.2.2 SR2`, `§2002:14.8.2.2 SR2`).
- Report writer: CONTROL `§2023:13.18.16.3 SR4` is `§2014:13.18.16.2 SR4`, `§2002:13.16.15.2 SR4`; TYPE `§2023:13.18.57.3 SR10` is
  `§2014:13.18.57.2 SR10`, `§2002:13.16.55.2 SR10`; SUM RESET `§2023:13.18.54.3 SR8` is `§2014:13.18.54.2 SR8` and `§2002:13.16.52.2 SR7`
  (2002 has one SUM syntax rule fewer before it).

**Fixed in the same file (plain-text 2023 citations a two-arm scan cannot count).** The MULTIPLY no-multiplicand and DIVIDE no-INTO/BY guards cited
`ISO §2023:14.9.26.2` and `ISO §2023:14.9.12.2` at every edition; each is now a four-arm `CiteRule`.

**Goldens.** Six `pb6488-s4-*` Wise Owl refusals (ADD at 2002 and 2014, SUBTRACT GIVING, MULTIPLY, DIVIDE GIVING, COMPUTE at 2002) pin the edition's own clause.
