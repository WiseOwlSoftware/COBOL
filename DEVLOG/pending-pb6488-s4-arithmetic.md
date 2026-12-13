## PB6488 S4 (part one): the arithmetic verbs and the shared resultant screen cite each edition's own rule

**Re-probe.** At the base, `ADD 1 TO A` with `A PIC X(4)` at `--std 2002` printed COBOL1675 citing `ISO §2023:14.9.2.3 SR2`, another edition's clause;
the same held for SUBTRACT, MULTIPLY, DIVIDE and COMPUTE at 2002 and 2014, and for the report writer's CONTROL, TYPE and SUM RESET operand screens.

**Fix.** `EditionRule`, the rule a shared screen receives as data, now takes four required arms (1985, 2023, 2002, 2014), so no caller can leave an
edition citing another's clause. Its 19 constructions name each edition's own syntax rule. The 18 two-arm `Cite`/`CiteRule` calls of
`ArithmeticBinder.cs` gain `y2002:`/`y2014:` arms, and its two plain `ISO §2023` format citations become four-arm calls. Every new locator was checked
with `cite.py --check` in its own edition; the clause map is in `kb/Work/PB6488/2026-12-12-s4-arithmetic-part.md`.
`TwoArmCiteRatchetDriftTests.Baseline` 428 to 409.

**Goldens.** Six WiseOwl refusals `pb6488-s4-*` (ADD at 2002 and 2014; SUBTRACT GIVING, MULTIPLY, DIVIDE GIVING and COMPUTE at 2002) expect the edition's own clause.

**Tests.** RepoDrift TwoArmCite 18/18; Unit (Arithmetic|Report|Compute) 990/990; Conformance (arithmetic and report clauses) 128/128; the six new refusals 6/6.
