# 2026-12-12 — COBOL0841 and COBOL0829: two more messages of the same family

Filed 2026-12-12; source `E:/COBOL-coord/scratch/reports/w20262474a-PB7021-report.md`, new defects 2.

**Finding.** At `--std 2002`, COBOL0841 (class does not implement an interface's method) and COBOL0829 (override signature
mismatch) print `ISO §2023:9.3.8.2.3 rule N`. The conformance-between-interfaces clause of 2002 is §2002:9.3.7.1.2. Same family
as PB7022's three messages and as PB6717 (the conformance relation citing its edition's chapter).

**Repro (the report's probe2 and probe3 output).** Both print `ISO §2023:9.3.8.2.3 rule 1` at 2002.

**Sites.** `src/WiseOwl.Cobol.Compiler/Oo/OoConformance.cs`: `MethodConformanceMismatches` writes `§2023:9.3.8.2.3 rule 1`, `rule 4`,
`rule 8`, `rules 5a/5c2`, `rule 5 d)` and `rule 9` literally; `ReturningCircularity` does the same.

**Citation check (run 2026-12-12).**
- `python scripts/spec/cite.py --check "§2002:9.3.7.1.2 p1" "If an interface interface-1 and an interface interface-2 are the same interface, they conform to each other"` answers OK, titled "Conformance between interfaces".
- `python scripts/spec/cite.py --check "§2023:9.3.8.2.3 p1" "If two interfaces are of the same interface, they conform to each other"` answers OK, the same title.
- The clause number is therefore confirmed for both editions. The rule numbers are not: §2002:9.3.7.1.2 prints its rules as `9)` list
  items (a `--find` for the RAISING rule gives `§2002:9.3.7.1.2 GR9`), and the 2002 numbering of rules 1, 4, 5 and 8 was not
  mapped here, so the implementer must derive each 2002 rule number from the 2002 text and check it before writing it.

**Fix shape.** As PB7022's: take the clause and rule designators from the edition's table (the `ConformanceClauses` shape PB6717
landed) in place of the literals, and a golden at 2002 for each of COBOL0841 and COBOL0829.
