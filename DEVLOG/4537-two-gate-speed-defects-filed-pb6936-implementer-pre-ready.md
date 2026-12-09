## Entry 4537 — 2026-12-08 14:00 PST — Two gate-speed defects filed: PB6936 (implementer pre-READY Conformance classes) and PB6938 (the differential's harness key)

PB6912 step 4b spent 5,941 s in two local gates. The first went red on one Conformance case that compiles a program held
in its own test source (PB6927). The implementer's oracle and preflight never compile such a program, so PB6936 adds the
Conformance classes outside the suite theories to the pre-READY preflight whenever a compiler project changes.

Both gates also ran all 30,526 Conformance cases. Over the 35 gate logs on this host that ran the program differential
(PB4333), 29 carried 0 cases and found no pass at their harness key (26 distinct keys). The key folds every `everything`
input, including the whole Conformance test directory, `conformance-suite/` and the runtime, so nearly every landing moves
it. PB6938 measures what moves the key and re-classes those inputs by their real effect.

**P3 filed, and the pilot's stop rule.** PB6939 is plan r2's P3 (the IL printer over the emit module), the lead of
PB6918, PB6867 and PB6877. Measured before P3, plan r2's stop rule fired: C = 11,732 lines of churn in `src/` for P1a, P1b
and P2, against 1.5 × E = 5,550. PB6940 records account 1's decision: P3 proceeds, because its forward cost is no dearer
than a second emitter and it buys agreement by construction; no family wave is planned until the section 4.3 estimates
are re-stated at the measured ratio of about 2×.

