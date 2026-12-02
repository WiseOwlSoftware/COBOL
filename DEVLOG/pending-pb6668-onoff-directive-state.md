## PB6668: one ON/OFF directive event and one ON/OFF directive state

**Mechanism.** The R2 finding data-binding-11--duplication--f1#1 (pinned tree be8b678b3) named three binder classes,
`PropagateState`, `RefModZeroLengthState` and `LeapSecondState`, that were the same class line for line: a private
`DirectiveTimeline` field, `Empty`, `Build` with the same null/empty guard, and `IsOnAt` as
`TryLastInEffectBefore(...) && last.On`. Their three event records, `PropagateEvent`, `RefModZeroLengthEvent` and
`LeapSecondEvent`, were each `(int Line, bool On)`. The collection loop was already shared (`OnOffDirectiveStage.Collect`,
PB2156); the event type and the fold were not, so a fix to the guard or to the default-OFF rule had to be made three times.

**Re-probe.** At f6c9b6da28 the three files still matched the finding (read whole; only the doc comments and
`RefModZeroLengthState.IsUnspecifiedAt` differed).

**Fix.** `OnOffDirectiveEvent(Line, On)` now sits beside the one collector in `OnOffDirectiveStage.cs`, and `Collect` is no
longer generic (it builds the event itself, so each directive stage passes only its keyword and registry row).
`OnOffDirectiveState` (Binding/) carries `Empty`, `Build`, `IsOnAt` and `IsUnspecifiedAt`, and its doc comment says where
each of the three directives is folded (a source element's first line, a reference-modification site, a compilation unit's
first line) with the cite-checked rules. The three classes and three records are deleted. Every caller changed in the same
commit: `DirectiveResults`, `BindSession`, `BinderDriver`, `CheckingFold`, `DataBinder`, `CompileInputs`,
`FlagConformancePass`, `DirectiveStateRegistry`'s descriptions, the `CobolWordsMap` comment, three unit test files and five
design and conformance documents. `CompileInputs` now takes three parameters of the same type, so both of its
constructions pass them by name and a swap shows at the call site. The `RefModZeroLengthDirectiveProcessor` summary had two
stale claims (a "legacy pipeline" that no longer exists, and an edition gate the stage does not apply); it was rewritten
to match the code.

**Inventory.** Batch `w20262270f-pb6668-onoff-state`: GR-7.3.21.4-1, GR-7.3.21.4-3 and GR-7.3.23.3-1 re-sited their
`code-location` from the deleted files to `OnOffDirectiveState.cs#IsOnAt` (old sites retired, verdicts unchanged, GAP 0 → 0).
No row closes: `closes_rows: []`, the restructuring is behavior-neutral.

**Verification.** The build is 0 warnings and 0 errors. The neutrality oracle, targeted tests and audits are in the
report (E:\COBOL-coord\scratch\reports\w20262270f-PB6668-report.md).
