## Entry 4235 — 2026-12-01 09:04 PST — PB1754 wave 20262246 group E: eight R2 restructurings (intake memo, wide bodies, alphabet record, zoned layout, locale resolver, culture rule, domain citation, implementor variables), PB3235 retired

Eight behavior-neutral R2 findings of the architecture review (cluster PB1754), one group, one branch; PB6267 is split to a
successor and PB3235 was already fixed. Every mechanism was re-probed on the branch's own tree before it was changed.

**PB6268, one intake per intrinsic argument.** Re-probe: `IntrinsicRenderer`'s lane predicates (AnyDecRaw, AnyRealArgument,
AllRealArguments, AnyFloatItemArgument, AnyApproximateArgument, AlignedOperands, SelectionPastReceiverHeadroom,
ArgumentRoundsAtLift), `RenderWide` and the chosen arm each rendered the call's arguments, and a nested call was rendered whole by
each reader of its parent. Fix: `RawWideArg` is memoized per argument node (by reference), position and rendering context
(`IntakeKey`); rendering has no effect but its text. `IntrinsicIntakeOnceTests` compiles a depth-24 `FUNCTION ABS` chain: with the
memo it passes in 2 s; with the memo disabled the same test did not finish in 90 s (`timeout` exit 124), the structural guard the
note asked for.

**PB6559, the wide-argument bodies are named.** Re-probe: the `…Real` half was already named by PB2627 (`Binary64Bodies`); the
`…Wide` half was still `RuntimeApi.Intrinsic(method + "Wide", …)`. Fix: `RuntimeApi.IntrinsicBody.{Sin,Cos,Tan,Log,Log10,Acos,Asin}Wide`
(nameof-anchored) and one `IntrinsicRenderer.WideBodies` table; `WholeRangeBodiesDriftTests` holds it to the `ExactIntake.Wide` members.

**PB6537, one AlphabetDef.** `NationalAlphabetDef` is deleted; `AlphabetDef` carries `CodedSetClass` and `HasCollatingSequence`, built
by `AlphabetDef.Alphanumeric` / `National`. The three duplicate overloads collapse (`ConfigurationNames.Declare`, `CollationEmit.New`,
`SpecialNamesBinder.RangeCollationOf`) and the two-armed consumer branches read one value (`NonIdentity`, `CollatingAlphabet.Declared`).
`architecture-edges.json` ratchets down the six `NationalAlphabetDef` pairs.

**PB6556, one ZonedLayout.** The NumericSign switches of `FormatZoned`, `ParseDisplayMagnitude`, `DisplayDecimal`, `DeSignImage` and
`IsNumericZonedImage`, and `OverlappingMove.Zoned`'s geometry, read `ZonedLayout` (position, extra width, separate versus over-punch,
the sign read). Each reader keeps its own handling of content that is not a valid representation, so the change is neutral;
`ZonedLayoutTests` pins the layout to §2023:13.18.52.4 GR5a, GR6a and GR6b.

**PB6425, LocaleCollationResolver.** The tag and ORDER TABLE resolution moves from `CollationEngine` to
`Collation.Locale.LocaleCollationResolver`, `ResolvedLocaleCollation` gets its own file there, and `Collator.GetKeyCached` is deleted so
the collator core names neither the CLDR builder nor the key cache. One `Collation -> Cldr` edge remains (`TailoringRules.Candidates`
reads `CldrLocaleLoader.Chain`, added by PB6137 after the pin), recorded in DESIGN-architecture-review §8.1 and the report.

**PB6429, implementor variables.** `COBOL_COLLATION_CACHE`, `_EVICTION` and `COBOL_CLDR_DIR`, and the sibling sweep's
`COBOL_COLLATION_DIR`, `COBOL_COLLATION_WARMUP`, `COBOL_USER_LOCALE` and `COBOL_SYSTEM_LOCALE`, are `WISEOWL_COBOL_*` (no alias);
`CacheEvictionStrategy.SizeBased` is `FirstInFirstOut` and the second spelling `size` is refused. The external-switch family
`COBOL_<SWITCH-NAME>` (DOC-A.1-191) is left as a lead.

**PB6282, one culture rule.** `InvariantCultureScope` stays the rule; `CodeGen/.editorconfig` states it to CA1305; 33 explicit
`CultureInfo.InvariantCulture` arguments at compile-time formatting sites are deleted; `RoslynBackend.Neutral` keeps a site suppression
for its UI-culture contract; `EmitScopeDriftTests` holds every backend emission under the scope.

**PB6345, one domain citation path.** `IntrinsicSig.DomainRule1985` (seven hand-written strings) becomes `DomainRule1989`, the rule
number; `IntrinsicCitations.DomainRule` composes the paragraph from `Paragraph1989`, and the renderer asks it through
`IntrinsicSig.DomainRuleAt` (naming `IntrinsicCitations` from CodeGen would have been a new layering pair).

**PB3235 retired.** Re-probe: the backend seam and the driver name no Roslyn type (PB4272, d7bb072ac2) and every phase reports one
`Diagnostic` record (PB5925, 10be2f9449); the addendum records the evidence and the residue.

**Rows.** No inventory row closes; seven rows' witnesses are re-sited through record_verdicts batches (GAP 0 -> 0 at 2023,
1025 -> 1025 at 2002).

**Verification.** `compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 24062 cases (baseline c612a10548b3, new 06a7016dcea3) ===`
(the seven notes through PB6268), re-run at the final head as the report records; targeted Unit filters green (collation/locale
553, alphabet/collating 872, numeric/zoned 1717, intrinsic 937); RepoDrift 270 green after the ratchet and the witness batches;
self-tests of the three changed scripts green; semgrep verify PASS.

