## Entry 4298 — 2026-12-02 20:26 PST — PB3252 slice 1 and two PB6234 steps: the sign position is a typed fact, and the override resolution and the object-reference facts leave the class table

Wave 20262278 group A (kb/Work PB1754's fix lane) was dispatched with five notes that share no file: PB2622, PB3231,
PB3252, PB3289 and PB6234. Each is a mechanism of its own, and none was started by the predecessor (w20262274a), so this
branch takes the first slice of PB3252 and leaves the other four open and untouched.

**The re-measure.** On main b841e50e51, `PicInfo.SignKind` was a `string` holding a runtime `NumericSign` member's name
(`"TrailingOverpunch"`), and three readers decided COBOL rules on that text: `DataItem.ElementaryImageWidth` and
`DataItem.DisplayTextWidthOf` (`SignKind is "LeadingSeparate" or "TrailingSeparate"`), `MoveEmitter`'s 1985 figurative
width (the same pattern again), and the CODE-SET screen (`!SignKind.Contains("Separate")`, now in
`CheckCodeSetRecordItemsPass`). `IntrinsicBinder.FoldFrom` chose the HIGHEST-ALGEBRAIC carrier by comparing
`PicInfo.ClrType` with `"float"` and `"double"`.

**The fix.** `PicInfo.SignKind`, `PicInfo.SignKindFor` and `PicRecord.SignKind` are `NumericSign`. `PicInfo.HasSeparateSign` and
`PicInfo.ZonedWidth` state the §2023:13.18.52.4 GR6a rule once, and the four readers ask them. The repository attribute keeps
the member's name, so the persisted schema is unchanged: the renderer writes the enum's name, and
`RepositoryReader.Fields.NamedKind` reads it back and refuses a name no member carries. `PicInfo.IsBinaryFloat` is the
typed fact `IntrinsicBinder` asks, and `ClrType`'s float arm reads it. Three new `PicInfo` members join
`StrongTypeModel.ProfileMember` neither compared nor keyed, so no type-identity key changes. The `BackendContract` L9 row
loses three members, and DESIGN-backend-abstraction §1.3 L9 says what was removed.

**What was tried and reverted.** Moving `PicInfo.ProfileInitializer` to the backend as `RuntimeApi.NumProfileOf` built and
passed, but `code_read_landing.py` refused it: the stored 1985 code read `1985-GR-VI.5.12.4-4` names
`PicInfo.cs#ProfileInitializer`, and a static function's text differs from the method's (`pic.` before every member), so it
is not a pure move and owes a re-read. The move waits for that read; the addendum
`kb/Work/PB3252/2026-12-02-slice-1-signkind-typed.md` lists it, the `ClrType`/`DefaultInitializer` slice (keyed members of the
type-identity key, with `ElementType`, `FieldType`, `ListedFieldType` and `HostType.CsType` behind them), the
`ObjectRefDescriptor` slice and the omitted-formal names. PB3252 is `half`.

**PB6234 step 1: `OverrideResolver`.** `OoClassTable` (1,153 lines at the base) held five concerns with state of their own, and
DESIGN-architecture-review §8.3 had no row for it. Row (13) now designs its decomposition. Step 1 moves the override
resolution into the static `Oo/OverrideResolver.cs`: the OVERRIDE / FINAL marking (§2023:11.7.3 SR3, SR4 a)), the
§2023:13.18.42.3 SR4 property-name screen and the C# method-slot naming (`ResolveOverrides`, `MarkRoster`,
`ScreenInheritedPropertyNames`, `NameMethodSlots`). It reads the table's lists through the table's own members and takes the
source map, as `OoConformance.ValidateInterfaceInheritance` does, and `BinderDriver.Bind` calls it at the same point.
`OoClassTableDecompositionDriftTests` pins the seam. Two `record_verdicts` batches re-site the witnesses
(`resite-pb6234-2023.json`: 6 rows changed, GAP 0 → 0; `resite-pb6234-2002.json`: 6 rows, GAP 1025 → 1025). PB6234 is
`half`, and its addendum orders the four remaining steps.

**PB6234's second step: `ObjectReferenceFacts`.** The static `Oo/ObjectReferenceFacts.cs` takes the §2023:11.8.4 GR2
implements closure (`ImplementsClosure`) and the one derivation of an `ObjectReferenceOperand` (`Facts`, behind `SetOperand`,
`DescribedOperand` and the pair `SetOperands`) that the SET table and the run-time descriptions read. The text is unchanged but
for `table.Names` and the table as first parameter; seven callers name the new type. The drift test gains its row, and two
`record_verdicts` batches re-site the witnesses (`resite-pb6234-facts-2023.json`: 5 rows, GAP 0 → 0;
`resite-pb6234-facts-2002.json`: 3 rows, GAP 1025 → 1025). The addendum `2026-12-02-step-object-reference-facts.md` records it.

**Self-review.** Architecture: the model carries the runtime enum, which `compiler.model` may name; no C# text was added.
Full code: each replaced pattern was `Signed && SignKind is LeadingSeparate or TrailingSeparate` (the `is` binds before
`&&`), which is `HasSeparateSign` exactly; `IsBinaryFloat` is true exactly where `ClrType` answered `"float"` or `"double"`
(category numeric, a float usage, not FLOAT-DECIMAL). Performance: no allocation added; an enum compare replaces string
compares. Duplication: no copy of the separate-sign rule is left in the compiler (the runtime's `ZonedLayout` is the
runtime's own).

**The oracle.** `=== ARCH-ORACLE: DIFFERENT — 2 of 24065 cases differ (baseline b841e50e5177, new 599299d6dc93) ===`, both
explained: `suite/2002/pb1522_replace_before_parameterized_expansion` and `suite/2002/pb759_parameterized_class` emit a
parameterized-class expansion whose `ExpansionKey` and `resolution`/`actual` parts digest the actual's repository record, and
`ExpansionKey.Canonical` writes a string as `"17:TrailingOverpunch"` and an enum as `NumericSign=0`. The digests differ; the
identity they decide does not (two records' keys are equal exactly when their sign positions are), and every other byte of
the 24065 cases is identical. A repository compiled before this landing re-expands once against the new key. PB6234 step 1
adds no difference: `=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 599299d6dc93, new 2cddf1110f40) ===`, and against the
base the same two cases differ (`DIFFERENT — 2 of 24065`, baseline b841e50e5177, new 2cddf1110f40).

**Targeted tests.** PB3252: Unit `Passed! - Failed: 0, Passed: 44087`; RepoDrift `Passed! - Failed: 0, Passed: 273`;
Conformance (SIGN, CODE-SET, HIGHEST/SMALLEST, TYPEDEF, STRONG, LENGTH, the external repository, TierC)
`Passed! - Failed: 0, Passed: 2197`. With PB6234 step 1: Unit had one red, `NameTableOwnershipDriftTests` (the moved SR4 name
comparison's classification still named `OoClassTable`), fixed in `name-comparisons.json`, then
`Passed! - Failed: 0, Passed: 11` for it and the new drift test; RepoDrift `Passed! - Failed: 0, Passed: 273`; Conformance (the OO
cases: CLASS, METHOD, INVOKE, INTERFACE, PROPERTY, OVERRIDE, FINAL, INHERITS, parameterized) `Passed! - Failed: 0, Passed: 2227`.
With `ObjectReferenceFacts`: `=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 2cddf1110f40, new f168f4cbfc07-dirty) ===` (the
dirty tree is this step's diff); Unit `Passed! - Failed: 0, Passed: 44093`; RepoDrift `Passed! - Failed: 0, Passed: 273`;
Conformance (the OO filter above plus OBJECT, IMPLEMENTS and §14.9.39) `Passed! - Failed: 0, Passed: 2695`.

