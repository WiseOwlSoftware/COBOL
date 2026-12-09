## Entry 4526 — 2026-12-08 10:50 PST — PB1754 R2 unifications: the binder's drain, operand classifier and severity; the numeric kernels' landing, division, digit drop and size errors

Wave 20262246, group C (fix lane, PB1754 campaign). Nine R2 findings of the architecture review, each behavior-neutral,
landed as one checkpoint each; two more of the group (PB6531, PB6534, the CobolVarGroup decomposition) are a separate
mechanism and are handed on (the report's NEXT). Every note was re-read on the tree at 6b9d926a63; each R2 scenario
held as written (process-only findings: the "re-probe" of a duplication is reading the duplicated sites, which were all
present).

**PB6421, one severity.** `EditionSeverity {Error, Warning}` and the frontend's `DiagnosticSeverity {Info, Warning,
Error}` were bridged by hand in `DiagnosticBag.Report(EditionVerdict)`, `BagSink.Report` and `EditionContext.Report`,
each mapping "not Error" to Warning. `DiagnosticSeverity` moved to `WiseOwl.Cobol.Editions.Diagnostics` (layer 1, beside
the descriptor whose column it types), `EditionSeverity` was deleted and every use renamed; the two frontend bridges pass
the severity through and the binder's switches on it, an Info edition diagnostic (which `EditionSeverityPolicy` never
produces) being an UnreachableException rather than a silent warning. The stale "P7 diagnostic merge; deferred" comments
now describe the result. Two Frontend files that also see `Frontend.Diagnostics.DiagnosticDescriptor` take a using alias.
`compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 24062 cases (baseline 6b9d926a635c, new a5a64013909c) ===`.

**PB6312, one owner of the pending-list drain.** `ExpressionBinder.IdentifiedAtStore`, `ArgumentOrder` (its own
`(int PreOps, int Properties)` mark and its splice of property GETs), OoBinder's two property translators and — found by
the sibling sweep — `CorrespondingBinder`'s per-pair identification each drained a pending list themselves, and the
pre-op drainers stamped the operand-evaluation steps by hand. `OperandEvaluationWindow` now owns every drain: `Capture`,
`TakeOperandSteps`, `TakePropertyOps`, `PlacePropertyGetsAtArgument`; ArgumentOrder marks with the window's
`PendingMark`. The property prelude of `ObjectPropertyResolver` stays a hand-off (it stamps nothing; its steps travel with
the reference's GET) and DESIGN-architecture-review §8.3 now names it beside `SendingValueTemp.Positioned`;
`OperandEvaluationWindowDriftTests` refuses any other `DrainFrom`. Oracle IDENTICAL (26475fd30096).

**PB6313, one classifier of a bare data reference.** `FieldOperand` and `RefExpr` spelled the same seven-arm chain.
`ExpressionBinder.ClassifyBareReference` now answers the closed union `BareDataReference` in the one precedence and both
switch on it; the LINAGE-COUNTER refusal is worded once. The sweep found the other `KeywordOmittedFunction` askers
(CALL, INSPECT, SET, the message and OO binders) to be slot-specific interceptions of one arm, not copies of the chain.
`BareDataReferenceDriftTests` holds it. Oracle IDENTICAL (68e95eb907f3).

**PB6557, the size error's names.** About thirty `new CobolSizeError(detail, "EC-SIZE-…")` raises spelled the level-3 name
inline. The constructor is private now and every raise is a named factory carrying an `ExceptionCatalog` constant
(`Overflow`, `Underflow`, `Truncation`, `Exponentiation`, `IncompatibleData`), the facts several lanes raise having one
wording (`AlignmentTruncation`, `BeyondCarrier`, `IntermediateOverflow`, `QuotientOverflow`); every message text is
byte-identical to its site's. A first regex pass matched across two raises in `CobolDec.RejectNonFinite` and gave the NaN
raise the wrong name; read in the diff and fixed before the commit (it is `IncompatibleData`, EC-DATA-INCOMPATIBLE).

**PB6532, one landing past the carrier.** `Int128Landing` (`Land`, `LandAppended`, `LowOrder38`) is the fits / checked
raise / low-order-38 rule `CobolDec.TransferWide`, `CobolDec.ToUnscaledCore`, `CobolBig.Land` and
`CobolExact.QuotientAtScale` used to write each; `CobolBig.TenTo38` and `PastTheCarrier` are gone (the class is not
`CarrierLanding`: that name is CallAbi's).

**PB6555, the 256-bit primitives on CobolWide.** `Mul128` moved; `DivRemMagnitude` is the one shift-subtract division
(quotient and remainder), which `DivideMagnitude` and the new `DivRem` (256 by 128, raising a quotient past its caller's
bound where `CobolDec.DivRem256` dropped the bit) read; `CobolWide` no longer calls back into `CobolDec`.

**PB6535, the digit drop.** `TransferWide` and `Round34Wide` dropped one digit per `DivRem10_256` (six UInt128 divisions).
`CobolDec.DropDigits` drops up to 19 per `CobolWide.DivRemSmall` (one native division when the high word is zero, three
otherwise), the round digit and sticky read off the remainder; `Round34Wide` drops the count the bit length proves
(`DropTo34`). `DecimalDigitDropTests` checks it against the one-digit walk written over BigInteger (20000 random
magnitudes, counts 0..89, incoming round digits and sticky bits), `DropTo34` against the digit count, and `TransferWide`
whole against the stated arithmetic in every `CobolRounding` mode, shifts -80..80, checked and not.

**PB6533, one SDIDI quotient digit phase.** `CobolBig.TruncatedQuotient(magnitude, divisor, headroom, cap)` serves
`QuotientDec` (36/37) and `QuotientToOdd` (digits+1/digits), which differ only there and in the rounding after;
`QuotientToOdd`'s inline trailing-zero loop is now `CobolDec.ToPreferredExponent`; `CobolDec.QuotientPlan` is the pre-scale
and exponent `Div` and `DivTruncatedToOdd` both derived.

**PB6554, no BigInteger in CobolFloat.** `CobolFloat.Decompose` was `CobolBig.SplitBinary64` again; it, `ExactRatio` and
`ExactScaled` are deleted, and the cold arm of `TryExactScaled` and the low-order digits are `CobolBig.TryLandBinary64` and
`LowOrderDigitsOfBinary64`. semgrep wiseowl-cobol-no-biginteger 43 → 27 on the old base; after main's PB6913 (the code-ban rules skip comments) the merged tree measures 17 (`verify.py`), the baseline locked at 17. The moves also re-point what tracks the members: the run-time §2023 message ratchet (`runtime-message-2023-ratchet.json`) records the moved size-error and group-geometry lines at their new files (39 lines over the eight files become 32, no new message), and eight inventory rows (`record_verdicts.py` witness batches) cite `VarGroupConversion`, `VarGroupComparison.Compare` and `CobolBig.LowOrderDigitsOfBinary64` in place of the members' old homes.

**Register and pins.** The nine notes are `landed` with `closes_rows: []` (their recorded reason: behavior-neutral R2
restructuring), their Sites paragraphs extended to the diff. Two public members left the runtime surface
(`CobolSizeError`'s constructor, `CobolFloat.LowOrderDigits`): `abi_pin.py bump --runtime-major` (36 → 37).
`binder-member-readers.json` drops CorrespondingBinder as a reader of `DataBinder.Procedure`.

**Self-review.** Architecture: one owner per mechanism (the window, the classifier, the landing, the 256-bit division);
no forwarders left (the deleted wrappers' callers name the owner). Full code: every rewritten path was checked against the
cited rule it carried and, for the numeric kernels, against an independent BigInteger reference. Performance: the digit
drop is the hot-path gain; `DivRem` replaces a fixed 256-iteration loop with one from the dividend's top bit. Duplication:
the three severity bridges, two mark types, two classifier chains, four landings, three divisions and two SDIDI digit
phases are each one now.

**Tests.** Unit, whole project: `Failed: 2, Passed: 43664` before the pin and reader-list updates (the two drift tests that
named them), then those `Passed: 6`; numeric filter `Passed: 27788`; conformance targeted and the audits in the report.

**Replay onto main 6df66cac2e (wave 20262381 group B).** The predecessor (wave 20262246 group C) returned SPLIT; its ten
commits were cherry-picked onto main. Main's newer sites follow the unified shapes: `FlagDirective` and `CilRefusal` take
`Editions.Diagnostics.DiagnosticSeverity`, `ValidateBinder` asks `LiteralAliasOf` / `AliasOperand`, and
`RuntimeApi.SizeRaisingImage` throws `CobolSizeError.Truncation(detail)`, now a public generated-code factory since the
constructor is private. `BareDataReference` is a `closed record` (its two hand `UnreachableException` arms gone; CS8509
guards the switch), `EditionContext.Report`'s enum arm is pinned in the throw-arm ratchet, and the correctly-rounded BCL
list names `Int128 -> UInt64` and the four-tuple constructor the 256-bit division reads. `RoslynBackend` now names the
one `DiagnosticSeverity`, so `architecture-edges.json` allows backend.csharp -> editions (DESIGN-architecture-review layer 3).
Runtime major 41.

**PB6531, CobolVarGroup split.** The 952-line carrier is the record (accessors, component stores, `Slice`, `Concat`,
`SplitTail`, `JoinTail`); `VarGroupConversion` (Reshape, Overlay, the four fixed-image crossings), `VarGroupComparison`
(the §2023:8.8.4.2.17 compare), `VarGroupRunCodec` (RunOf, WindowOf) and the internal `VarGroupGeometry` (atom geometry,
the two weak caches, `Correspondence`) are their own types; the layout kinds are the internal `GroupLayoutKind`, and
`SpacesFor` / `TrimTrailingSpaces` are `NationalImage`'s. Callers and the emitted text name the new types; no forwarder.
`RunUnitStateDriftTests`' documented process stores follow the two caches to `VarGroupGeometry`.

**PB6534, one component list.** `CobolVarGroup(string Fixed, VarComponent[] Components)`;
`VarComponent(Content, Elements, Created)` carries one component whole. Slice, Concat, SplitTail, JoinTail, Reshape and
Overlay move components whole (Overlay still drops `Created`, as the three-array form did); the emitted composer
(`GroupImageCodec`) and a host published record's `__Var` (`PublishedRecordEmitter`, `CobolVarGroup.ValueComponents`)
state each component in one expression. `ElementList`, `CreatedList` and the composer's `CarriesNested` /
`CarriesDynTable` are deleted. The emitted C# changes shape by intent; behaviour is unchanged (each component's
`Created` is the same `__byReference ? … : null` the parallel list held).

**Tests (this session).** Unit, whole project after PB6534: `Failed: 1, Passed: 45902` (the run-unit drift test naming
the moved caches), then the targeted filter `Passed: 113`; Conformance, variable-length groups, dynamic-capacity tables
and DYNAMIC LENGTH: `Passed: 128` (e.g. `pb204_vlg_invoke` 2023 Passed).

