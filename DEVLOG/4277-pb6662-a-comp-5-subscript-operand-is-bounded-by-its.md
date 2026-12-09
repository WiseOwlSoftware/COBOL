## Entry 4277 — 2026-12-02 08:11 PST — PB6662: a COMP-5 subscript operand is bounded by its container, not its PICTURE; PB6667: the RENAMES tiler reads RecordLayout's one offset walk; PB6675: the repository importer asks RepositoryVocabulary's pairs; a drift test refuses a second translation; PB6668: one ON/OFF directive event and one ON/OFF directive state

### PB6662: a COMP-5 subscript operand is bounded by its container, not its PICTURE

`Position.Bound` (the worst-case walk behind `ExceedsLongArithmetic`) sized a `PositionItemRead` by `pic.Digits + TrailingPScaling`.
A BinaryCapacity item (COMP-5, BINARY-CHAR..-DOUBLE) owns its whole container range, so `PIC 9(5) COMP-5` holds up to
4294967295 and the walk undercounted it: `T(A * B * C + D)` with A = B = 2147483648, C = 4, D = 5 bounded at about 1e15,
stayed on the C# `long` fast path, and wrapped 2^64 + 5 to 5.

Re-probe on this build before the fix: with `T OCCURS 8` the reference addressed T(5) and raised no condition (the program
printed only `AFTER`). After the fix the subscript is materialized through the expression binder, the true value 2^64 + 5
is past 8 and EC-BOUND-SUBSCRIPT exists (`HANDLED=EC-BOUND-SUBSCRIPT`, then `AFTER`). The fix reads `PicInfo.UnscaledDigitBound`,
the one carrier-bound fact, in place of the local formula; `Math.Max(..., pic.Digits)` keeps the PICTURE as a floor and the
trailing P positions are added on top (they scale the value read). Digits-form reads (non-numeric, `--permissive`) are unchanged.

Sibling sweep: `grep -rn "pic.Digits" src/WiseOwl.Cobol.Compiler/Binding/Model/Position.cs` leaves no other PICTURE-digit bound; the
other consumers of an item bound (`ExpressionExtent`, `NumericLaneOf`, `FunctionValueLane`) already read `UnscaledDigitBound`.

Golden: `conformance-suite/cases/8.4.2.3-Subscripts/pb6662_binary_capacity_subscript_past_long` (table of 8 so the wrapped value
5 is in range and only the true value raises the condition; verified red against the PICTURE-digit bound). No refused program:
the change adds no diagnostic, it is a run-time condition. Verdicts: `generate.py --check` GREEN (11510 tests); the new case
and its neighbours Passed 3/3; Unit filter (NativeExactPowerAndPositionBound, Subscript, PositionCarrier) Passed 89/89.

### PB6667: the RENAMES tiler reads RecordLayout's one offset walk

**Mechanism.** `ResolveRedefinesPass.Run` placed a level-66 `RENAMES data-name-2 THROUGH data-name-3` window with a local
`Offset(DataItem)` that summed the `OccupiedBytes` of the non-redefining siblings before an item, beside
`RecordLayout.OffsetInRootWithEveryIndexOne`, the walk the key windows, SR20 and the emitter read, which advances by
`ExactPhysicalAdvance`. Its own comment claimed it used "the ONE recursive storage function". Re-probe on f6c9b6da28: the local
walk was at ResolveRedefinesPass.cs:169-180, the only match in the compiler for a `foreach` over a parent's `Children` that
stops at the item being placed.

**Fix.** `RecordLayout`'s walk is now the private `WalkEveryIndexOne(record, visit)`. `OffsetInRootWithEveryIndexOne(item)`
asks it for one item, and the new `OffsetsInRootWithEveryIndexOne(record)` asks it for every item of a record in one pass. The
tiler places every leaf of a record, so asking the one-item walk per leaf would make it quadratic. The window, its
§2023:13.18.45.3 SR11 extents and the greedy tiling (PB96, PB986, PB2466) moved into a new type,
`Binding/Passes/RenamesWindowTiler.cs`, which reads only those offsets. `Run` keeps the diagnostics and calls the tiler. The
220-line body with six local functions is now a call. DESIGN-data-model §2.6 names the one walk and its two entry points.

**Neutrality.** The two walks agree for every item until `ClassifyRedefinesClassesPass` gives an item a class, and this pass
runs before it. `python scripts/arch/compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 24064 cases (baseline f6c9b6da28f7,
new b340679681b0-dirty) ===`.

**Tests.** `RecordOffsetWalkDriftTests` (new): the whole-record answer equals the one-item answer for every item of a record with
a redefiner and a table; a subordinate item is refused; no compiler source but `RecordLayout.cs` sums an item's earlier siblings
into an offset (the regex matches the deleted walk). Unit filter: `Passed! - Failed: 0, Passed: 90`. Conformance filter (the
RENAMES suite cases, NC252A, ThroughAliasGroupItemTests, RedefinesTargetTests, TypedefResidueTests, DataClauseEditionTests):
`Passed! - Failed: 0, Passed: 203`.

**Self-review.** Architecture: one walk, two entry points; the tiler holds no layout rule. Performance: the tiler takes one
dictionary per record with a THROUGH alias, where it used to re-walk the siblings for each leaf. Duplication: the sibling-sum
sweep found only the deleted walk. `ItemLength.PartsOf` sums its children's `OccupiedBytes` group-relative for the standard-data
layout, a second placement left as a lead.

### PB6675: the repository importer asks RepositoryVocabulary's pairs; a drift test refuses a second translation

**Mechanism.** `RepositoryVocabulary` is the one translation between the compiler's model enums and the repository's
persisted vocabulary (DESIGN-external-repository §6.2 rule 1), and its pairs are pinned by `RepositoryVocabularyDriftTests`.
The importer, `MetadataRepositoryProvider.MethodOf`, did not call them: it rebuilt a method's accessor mark with its own
`RepositoryAccessor` switch (`_ => '\0'`) and mapped `RepositoryRaisingKind` with a switch whose `default` arm meant
"interface". `AccessorMark` and `FromPersisted(RepositoryRaisingKind)` had no product caller (census R0-0084: test-only), so
a member added to either vocabulary would round-trip green while the importer read it as an ordinary method or an interface.

**Re-probe.** At f6c9b6da28 the two copies were present (`MetadataRepositoryProvider.cs:738` and `:750-765`) and the pair's
only callers were in `RepositoryVocabularyDriftTests` (grep of `AccessorMark`/`PersistedAccessor`/`RepositoryVocabulary.`).

**Fix.** `MethodOf` calls `RepositoryVocabulary.AccessorMark(r.Accessor)` and switches on
`RepositoryVocabulary.FromPersisted(raised.Kind)`, one arm per `RaisingTargetKind` member and a discard that throws
`UnreachableException`; the inline copies are deleted. The reader's `Kinds<T>` already refuses a value that is no member, so
no repository file reaches either discard. No behavior change.

**Boundary.** `RepositoryVocabularyDriftTests.NoCompilerSourceButTheVocabulary_TranslatesAPersistedMember` sweeps the committed
compiler C# (TreeScope `CompilerSources`, the vocabulary excepted) for a `case`/`=>` arm on a member of the nine translated
persisted enums; it checks its pattern finds every enum's arms in the vocabulary itself and catches both deleted copies
(planted lines). `ObjectReferenceKind` is not listed: its other switches read the runtime's activation vocabulary as such.
DESIGN-external-repository §6.2 rule 1 and its test list name the rule.

**Sibling sweep.** A grep for every persisted member in a switch arm under `src/` found only the two copies; the codec's
`RepositoryCodec.PropertiesOf` tests `RepositoryAccessor` with `is`, a fact of the record and no translation.

**Verdicts.** Build 0/0; `dotnet test` Unit filtered to the repository classes: Passed 179/179; the five vocabulary drift
tests passed, the new one among them. `compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 24064 cases (baseline f6c9b6da28f7,
new 945bc27c0e88-dirty) ===` (the dirt was this entry, the note and the design doc, none an oracle input).

### PB6668: one ON/OFF directive event and one ON/OFF directive state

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

