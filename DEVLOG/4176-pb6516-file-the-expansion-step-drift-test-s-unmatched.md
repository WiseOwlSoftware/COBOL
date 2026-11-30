## Entry 4176 — 2026-11-30 04:57 PST — PB6516: file the expansion-step drift test's unmatched pattern shapes

Filed kb/Work PB6516 from the PB6233 branch review (R1-1). `StepPattern` in `InitializeLaneDriftTests` matches only `case X` and `is X`; switch-expression arms, property-pattern arms and `OfType<X>()` are not matched and the witness test does not show it. No code changed; the note records the fix (extend the pattern, one witness per shape).

