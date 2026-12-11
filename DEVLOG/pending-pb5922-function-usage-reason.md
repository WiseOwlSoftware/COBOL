## PB5922: the STRING and INSPECT function-usage reason cites the rule of the edition

Re-probe (`STRING FUNCTION INTEGER(N) ...` and `INSPECT FUNCTION INTEGER(N) TALLYING ...` at --std 85, 2002, 2014, 2023):
COBOL1626 printed `§2023:15.2 4), 5) and 6)` at every edition, and STRING's closing rule at 2002 and 2014 printed `§2023:14.9.43.3 SR1`.

Fix: `IntrinsicArgumentRules.FunctionUsageReason` takes the edition and chooses through `EditionInfo.Cite`: §2002:15.1 GR2/GR4-GR6, §2014:15.2 items 2, 4-6, §2023:15.2 GR2/GR4-GR6, each quotation checked with `cite.py --check` (OK). COBOL-85 has no function-type rule, so its reason carries no citation. `StringUnstringBinder.Sr1Reject` now cites §2002:14.8.39.2 SR1 and §2014:14.9.39.2 SR1 (both checked). Callers: STRING (StringUnstringBinder), INSPECT SR1 and SR2 (StatementValidation).

Goldens: `pb5922-string-function-usage-{2002,2014}` and `pb5922-inspect-function-usage-{2002,2014}` (refused with COBOL1626 naming the edition's function-type rule); the four ran Passed in Conformance.trx. The 1985 and 2023 arms are unchanged in value (pb3665 goldens still pass).

Not done: the other 2023-only STRING/INSPECT citations without 2002/2014 arms (PB6488's sweep), COBOL1560, COBOL1707, the EC-REPORT-INACTIVE text (PB6488 S7).
