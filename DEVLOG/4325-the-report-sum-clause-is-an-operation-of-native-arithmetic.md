## Entry 4325 — 2026-12-03 09:41 PST — The report SUM clause is an operation of native arithmetic under ARITHMETIC IS STANDARD

PB6730 asked whether the SUM clause reads the arithmetic in force. §2002:8.8.1.3 (and §2014:8.8.1.3) lists "the SUM clause" beside the arithmetic
statements as an operation that uses native arithmetic when an operand has a usage of binary-char through float-extended. PB5648 decided the
arithmetic per operation of a PROCEDURE DIVISION statement; the SUM counter's additions are no statement, so nothing there asked.

Re-probe on this build (`OPTIONS. ARITHMETIC IS STANDARD.`, FLOAT-LONG 0.1, `SUM FL` over three GENERATEs, the same program with `ADD FL TO ACC`):
the counter printed `0.30000000000000000` under STANDARD at `--std 2002` and `2014`, `0.30000000000000004` under NATIVE and in ACC. So the question
was a defect, not an equal-output close.

Fix: the SUM clause is one operation (GR9 sums its addends together). `NativeArithmeticOperations.SumClauseUsesNativeArithmetic` decides it over the
written addends and the SOURCE operands of rolled addends; `IsCoveredArithmetic` treats a `reportSumGroup` as covering its expression addends, and
`OperandsOf` leaves the UPON detail and the RESET operand out (they are named, not added). `ReportWriterBinder` asks `BinderContext.SumClauseArithmetic`
once per counter, binds the addends under it and stores it on `ReportSumModel.NativeArithmetic`; `ReportWriterEmitter.SumAddition`, the one place
every arm (GENERATE-driven, UPON on another report, rolled, crossfoot) builds its closure, pushes it. The runtime file `ReportWriter.cs` is unchanged:
it only calls the closure. The flag pass's one `>>FLAG-NATIVE-ARITHMETIC` report per SUM clause is unchanged.

Goldens: `pb6730_sum_clause_native_under_standard` (2002 and 2014; the driven and the rolled arm, compared with the ADD statement) and
`pb6730_sum_clause_native_refused_85`. Verdicts: Conformance filter `DisplayName~pb6730` Passed 3 of 3; `DisplayName~native|sum|arith|report|flag`
Passed 1977 of 1977; Unit filter Flag/Report/NativeArith/SumOperand Passed 1000 of 1000.

Open edge: a rolled addend whose SOURCE names an entry of another report resolves through the enclosing report of the counter, so a native item
reachable only through the other report's scope reads as standard; no probe reaches it.

