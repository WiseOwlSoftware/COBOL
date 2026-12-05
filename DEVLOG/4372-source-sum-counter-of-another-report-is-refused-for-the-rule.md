## Entry 4372 — 2026-12-04 15:27 PST — SOURCE <sum counter> OF <another report> is refused for the rule it breaks (PB6754)

Re-probe at main e971cb83ed (so_q1.cob, --std 85): R1 and R2 each define sum counter SC and R1 writes `SOURCE SC OF R2`; the compiler answered COBOL2145 ("none is subordinate to the qualifiers"), which is false, since R2's SC is subordinate to R2. The rule broken is §1985:XIII.3.18.3 SR1 (a SOURCE sum counter must be part of the report the clause appears in).

Mechanism: `ReportSectionBinder.ReportSectionNameIn` screened by the counter's base word only, so the current report's own homonym let the qualified name through to `CounterResolver.SumCounterFamilyFor`, which searches the current report alone. Fix at the screen: `ReportNames.NamesOnlyCountersOfOtherReports` runs the one qualifier walk over every report's counters, and the base-word admission is withdrawn when the written qualifiers reach counters of other reports only. A name reaching none keeps the qualification rule's own error. Both SOURCE arms (identifier and arithmetic expression) share the walk; probes with a group-name qualifier and an expression operand also give COBOL2144, and `SC OF R1` still compiles and runs. The message now prints the written `SC OF R2` instead of `SCOFR2`.

Golden: `pb6754-source-counter-of-other-report`, refused at all four editions with COBOL2144 (UnitTestResults passed for 85, 2002, 2014, 2023). Registry: PB6754 landed; no inventory rows (message-wording defect). Carries PB6741's branch (DataItem external REDEFINES), reported separately.

