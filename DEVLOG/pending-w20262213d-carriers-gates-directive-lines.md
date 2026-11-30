## One carrier catalogue, a required conversion edition, and one directive-line pass (PB6443, PB6440, PB6438, PB6460)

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
