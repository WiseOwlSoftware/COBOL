## Entry 4159 — 2026-11-29 21:36 PST — Every runtime name in emitted text routes through RuntimeApi; RAISE binds its operand through the RAISING phrase's door; four CA1822 members static (PB6394, PB6373, PB6332); One carrier catalogue, a required conversion edition, and one directive-line pass (PB6443, PB6440, PB6438, PB6460)

### Every runtime name in emitted text routes through RuntimeApi; RAISE binds its operand through the RAISING phrase's door; four CA1822 members static (PB6394, PB6373, PB6332)

Wave 20262213 group B, three R2 findings of the PB1754 review over the ALTER-switch emitter's neighbourhood.

**PB6394 (CA1822).** `AlterSwitchEmitter.EmitFields` and `EmitSegmentState`, `ArithmeticEmitter.ScaleOf` and its
cascade `SubsidiaryShapeOf` read no instance state. They are static now, and `DispatchEmitter.EmitDispatcher` calls the
two ALTER members by type name. `DispatchEmitter` had no other use for its `AlterSwitchEmitter` constructor parameter,
so the parameter is gone and `UnitEmitters` no longer passes it. Re-probe: a `-p:AnalysisLevel=latest-all` build of the
compiler reports 66 CA1822 sites, none in the three files.

**PB6373 (the RuntimeApi ratchet saw only `Cobol*` names).** Measured with a widened guard: 236 spellings of 132
runtime members in the string literals of 24 CodeGen files. The guard missed all of them because their type names do
not start with `Cobol` (`ExceptionState`, `DispatchResult`, `HostLanding`, `AcceptSource`, `ProgramRegistry` and
others). The old rule also excused `CobolPassMode.*` and `CobolRounding.*` as typed arguments, yet some are written as
text. A Roslyn token rewriter (kept in the wave's scratch, not the tree) replaced each with a hole holding its new
`RuntimeApi.Access` constant (`$"{nameof(T)}.{nameof(T.M)}"`). A plain literal became an interpolated one with its
braces doubled. The emitted text is the same byte for byte. `RuntimeApiGuardTests` gained
`No_codegen_file_spells_a_runtime_type_into_emitted_text`, which reads the runtime assembly's exported type names by
reflection and counts them in every CodeGen file's string-literal and interpolated-text tokens. It reported the 236
before the routing (`guard1.log`, 24 files listed) and 0 after. DESIGN-architecture-review §8.3 (9) records the
measurement.

**PB6332 (two doors for one operand).** `EcBinder.BindRaise` had its own SELF arm: its own PB4153 screen, its own
`host.InMethod` check under COBOL0848, and `BoundRaiseObject(null)` emitted as `this`. The RAISING phrase went through
`RaisingObjectOperand`. That method is now `EcBinder.ObjectReferenceOperand`, shared by both statements. It binds a
computed identifier to its temporary, SELF and SUPER through `OoBinder.OoBindOoIdentifier`, and a data reference through
`ResolveSending`. It then checks for a USAGE OBJECT REFERENCE under the site's own descriptor and cites
`EcRaiseSite.Cite`. `BindRaise` keeps only its own §2023:14.9.29.3 SR2 (NULL and SUPER are not the raised object).
`BoundRaiseObject.Source` is no longer nullable. Intended output changes, all 13 cases the §4 oracle reports out of
23,858:
- `RAISE SELF` outside a method draws COBOL6002, as every other SELF position does (the pb4652 expectation is updated).
- At 2002 and 2014, COBOL0848 cites that edition's clause, §2002:14.8.28.2 SR2 or §2014:14.9.28.2 SR2, so COBOL0848
  leaves the open edition-citation sweep.
- A factory method's RAISE SELF raises SELF's temporary (`l1c23_raise_identifier_sending`, output unchanged).

SET Format 5 keeps its own SELF arm, because its rules name SELF.

**Self-review.** Architecture: each anchor is a nameof constant, so no runtime text is spelled outside the façade, and
the door is one method. Code: the RAISE and RAISING category messages had the same shape and now come from one
statement. Performance: the anchors are compile-time constants. Duplication: the second SR1 check and the second PB4153
screen for SELF are gone.

Three Unit drift tests read emitted spellings in the source (`CheckingScopeDriftTests`,
`CollatingComparisonClassDriftTests` and `ElementReturnProtocolDriftTests`). They now read the anchored spellings.

**Tests.** Unit: `Failed: 3, Passed: 43450` before those three tests were updated, then `Passed! - Failed: 0, Passed: 15`
for their classes. Characterization: `Passed! - Failed: 0, Passed: 38`. RepoDrift: `Passed! - Failed: 0, Passed: 270`.
Conformance, filtered to the drift, citation, RAISE, SELF, GOBACK and EXIT tests: `Passed! - Failed: 0, Passed: 1649`.
`generate.py --check` is GREEN, `work.py check` passes, and `semgrep/verify.py` passes with no count up.

### One carrier catalogue, a required conversion edition, and one directive-line pass (PB6443, PB6440, PB6438, PB6460)

Four R2 findings of the PB1754 review, all in the text stages around the logical line converter, landed as one
behavior-neutral group.

**PB6460 (modernize, IDE0032).** `MappedText.LineStarts` is `field ??= BuildLineStarts(Text)`; the hand-written
`_lineStarts` backing field is gone.

**PB6440 (a sink that carried semantics).** Re-probe: `LogicalLineBuilder.ReadsComments` was
`!fixedForm || gates is null || gates.FixedFormReadsFloatingComments` and `FormatSegments` screened `>>SOURCE` only for
`gates is { HasCompilerDirectives: false }`, so a conversion built without gates read `*>` as a comment and `>>` as a
directive at every edition. `CopyProcessor` defaulted to `dialectLevel: 85` with no gates, so every unit-test
CopyProcessor converted library text under 2002 rules while claiming 85. Fix: the gates are a required, non-null input
of the conversion (`LogicalLineConverter`, `FixedFormConverter`, `FreeFormConverter`, `LogicalLineBuilder`,
`CommentEntryResolver.Resolve`). The no-gates `NormalizeToFreeForm(string, InitialReferenceFormat)` overload is deleted.
`CopyProcessor` without the compilation's gates builds its own from its own edition and bag. The test callers that
passed null pass 2023 gates, the edition null behaved as. One test,
`TextManipulationStatementTests.TextWordLength_FollowsTheEdition_InPseudoTextAndLibraryText`, failed once its
CopyProcessor had gates: its 334-position free-form library line draws COBOL2653 (§2023:6.1 SR3a) as it does in the
product, so it now asserts only its own rule, COBOL2572.

**PB6443 (three in-band carriers, a dozen prefix tests).** `TextCarrier` in frontend.common is the one catalogue:
`DebugLine` (U+FDD0), `CommentEntry` (U+FDD1) and `CopyNote` (U+FDD2), with `IsAt`, `IsLine`, `HoldsLineAt`, `Strip`,
`RemoveFrom`, `OccursIn` and `At`. `DebugLineCarrier`, `CommentEntryCarrier.Prefix`/`Is`, `CopyProcessor.NotePrefix`,
`IsDebuggingLineAt`, `LineIsDebugging`, `TextWordScanner.IsCommentEntryCarrierAt` and `IsCopyNoteAt` are deleted.
`TextWordScanner.TryNext` asks `TextCarrier.At` once and skips the body of every carrier whose body is not program text,
so a fourth carrier is skipped without a new test. `TextCarrierDriftTests` pins distinct marks with no prefix overlap,
the lexer's `EXT_CHAR` exclusion of the marks, and that no front-end or compiler file spells a mark or a prefix compare.
Four inventory rows whose code-location named a deleted member were re-sited through record_verdicts batches
(1985-GR-XII.3.4-8, whose prose was restated; 2002-SR-7.1.2.2-12, 2002-GR-7.1.2.3-13, 2002-GR-7.1.3.3-11). No verdict
changed, and the GAP count stayed 0 → 0 at 1985 and 1127 → 1127 at 2002.

**PB6438 (seven stages, seven re-scans, seven guards).** `DirectiveLines` is the one directive-line pass of the post-COPY
stages. It splits the final text once and parses each line once, and it is the only thing that blanks a line
(`Consume`), so the hazard-H3 line count holds by construction. `DirectiveSiteProcessor`, `TurnDirectiveProcessor`,
`FlagDirectiveProcessor`, `CobolWordsDirectiveProcessor` and `OnOffDirectiveStage` (PROPAGATE, REF-MOD-ZERO-LENGTH,
LEAP-SECOND) take it and return only their results. The seven `CountLines` guards in `Frontend.Preprocess` and
`CountLines` itself are deleted. LEAP-SECOND reads the comment-entry resolver's text anew, because that stage rewrites
carried lines. `DirectiveLinesDriftTests` pins the shape, and the `CommentEntryResolutionOrderDriftTests` anchors moved
with the code.

**Neutrality.** `python scripts/arch/compare_oracle.py --no-build`:
`=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline dfbb5e33e2ab, new 5d1ccfe09b48-dirty) ===`.

**Self-review.** Architecture: the catalogue lives below its three readers' layers; the directive pass lives with its
stages. Performance: `TextCarrier.At` checks the two-character indicator before it compares any carrier, which is
cheaper on the scanner's hot path than the three full compares it replaces. Duplication: the
"is this position on a debugging line" test is now one member, where there were two spellings.

**Targeted tests.** Unit `Passed! - Failed: 0, Passed: 43462`; RepoDrift `Passed! - Failed: 0, Passed: 270`;
Characterization `Passed! - Failed: 0, Passed: 37`; `semgrep/verify.py` PASS (no count rose); `work.py check`
`✓ 5523 work items, all well-formed`.

