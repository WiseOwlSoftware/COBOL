## Entry 4475 — 2026-12-07 02:31 PST — COMPUTE of a sole nonnumeric literal with a size-error phrase is Format 1 below 2002, and the duplicated-section refusal has a witness

**PB6858.** At `--std 85`, `COMPUTE A = "5" ON SIZE ERROR DISPLAY "SE".` was refused COBOL2269 "this COMPUTE statement
specifies a boolean-expression" by the conditional-phrase selector before binding, though 1985 has no Format 2 (§2002:14.8.7.1
introduces boolean-compute). Re-probe on this tree reproduced it for ON SIZE ERROR and NOT ON SIZE ERROR. Root: the selector
(`ConditionalPhrases.BooleanCompute`) asked only `ComputeFormats.SoleFigurativeZero`, while `ArithmeticBinder`'s below-2002
re-route (PB6851) asked `SoleNonNumericLiteral`. Fix: `ComputeFormats` gained `PrintsBooleanFormat(edition)` and
`SoleFormat1Literal(b, edition)`; `Selector.AlsoPrinted` takes the edition in force, so the selector and the binder read one
rule. `MayAssociate`'s superset reading now keeps the target edition for the selector and uses a separate
`anyEditionConstruct` flag for the construct superset. Result at 85: COBOL0844 citing §1985:VI.6.2.1; at 2023 COBOL2269 unchanged.
Tests: `Refusal1985CitationTests` (six 85 cases, two 2023 controls).

**PB6859.** The reference that names a duplicated section itself (`PERFORM S1`, `GO TO S1` with two sections S1) had no
witness; the compiler refuses it today (COBOL2121). Added `pb6498-reference-to-duplicated-section-name-85` (refused at all four
editions).

Targeted: Conformance Refusal1985CitationTests+pb6498+ConditionalPhrase filter 29 passed; ConformanceSuiteTests 20579 passed,
0 failed; Unit ConditionalPhrase/EditionCite 114 passed; `generate.py --check` GREEN.

