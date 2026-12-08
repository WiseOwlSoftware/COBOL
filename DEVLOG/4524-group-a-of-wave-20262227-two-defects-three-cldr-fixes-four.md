## Entry 4524 — 2026-12-08 10:36 PST — Group A of wave 20262227: two defects, three CLDR fixes, four PlaceRenderer unifications, the constant binder in four types and one description demand

Wave 20262227, group A lands all eleven notes: PB6450, PB6374, PB6426, PB6427, PB6428, PB6269, PB6272 and PB6271 (wave 20262225
group C's six commits, cherry-picked onto f78e916275 unchanged), then PB3236, PB6446 and PB6447.

**PB6450, a PICTURE repetition by constant-name.** Re-probe: `01 MAX_LEN CONSTANT AS 5. 01 F1 PIC X(MAX_LEN).` and
`01 2ND-LEN CONSTANT AS 3. 01 F2 PIC X(2ND-LEN).` were refused at 2023 with COBOL2147 and COBOL1740. The repetition word
came from a hand-written `[A-Za-z][A-Za-z0-9-]*`. `IntegerOperandConstants.ExpandPicConstants` (PB6446 moved it) now reads every parenthesized run
through one compiled-once regex (`ParenthesizedRun`). A run counts as a word when it has the §2023:8.3.2.1 shape (`CobolCharacterRepertoire.IsWordShape`)
and a letter (§2023:8.3.2.2). After the fix the probe prints `[ABCDE][ABC]` and `5 3`. Goldens:
`13.10-Constant/pb6450_constant_word_repetition` (2002) and the refusal at 85.

**PB6374, B-NOT ZERO into a reference-modified boolean receiver.** Re-probe: `COMPUTE B(1:8) = B-NOT ZERO` stored 10000000,
where the whole item stored 11111111. `ArithmeticEmitter.EmitComputeBoolean` now sends a positionless value into a
`RefModPlace` through `PlaceRenderer.WriteFill`, the figurative slice fill MOVE uses (§2023:8.3.3.6.4 GR2). The probe now
prints 11111111, 11111111 and 00111100. Goldens: `14.9.8-COMPUTE/pb6374_compute_bool_all_refmod` (2002, with a run-time
slice length) and the refusal at 85.

**PB6426, the CLDR parser's one contract.** Malformed values used to escape `CldrLocaleLoader.ReadFile`'s closed catch:
escapes past U+10FFFF or naming a surrogate, an overlong `\x{}`, lone surrogates, a starred range across the surrogates, and
JSON values of the wrong kind. Each is now a FormatException, through `ScalarValue`, `CodePointAt` and the JSON `Text`
accessor. The new drift test found a sibling the note did not name: GetString throws InvalidOperationException on a
lone-surrogate JSON escape. **PB6427, one settings vocabulary.** `CldrSettings.With` is the one alias table for the
bracket keywords and the `-u-` keys, so a misspelt `de-u-ka-shifte` is now reported where it used to become non-ignorable
without a word. **PB6428:** the test-only and unreachable CLDR and key members are deleted (CollationKey's level lists and
byte image, TableForLocale, the IsWellFormed forwarder, Load/Root and CldrLocaleNotFoundException, ParseXml(string),
IsRecognizedCulture, FileNameStem, CodePointKey.CodePoints). `CldrLocaleLoader.ClearCache` is now internal behind the one
public reset.

**PB6269, PB6272, PB6271: PlaceRenderer.** Freeze, EvaluatesBesidesItsAddress and RootGuard now name every Place kind, so a
new kind is CS8509 (proved by removing one arm). DESIGN-architecture-review §8.5 wave 2 now names silent defaults. `ComposeVarGroup` is the one
var-group composition decision for five renderers; the extent table's window arm now asks the same `transfer` question as its
image twin. `ChannelOf` and `GroupValueChannel` choose a group's value channel once, and `ElementaryAs`, `ElementaryWrite` and
`Positions` replace seven bit/national twin pairs. Oracle: `compare_oracle.py --base eca17105c403` gives
`=== ARCH-ORACLE: DIFFERENT — 4 of 24042 cases differ`, the four ADDED goldens and nothing else.

**PB3236, one store of a numeric carrier.** Fourteen verb-emitter sites decided whether a receiver holds its storage image
with four predicates (StoreAsImage alone; with a REDEFINES view; with the numeric-image place) and then picked the float or
fixed encoder themselves. `PlaceRenderer.WriteCarrier(target, carrier, native)` is now the one store and
`PlaceRenderer.HoldsNumericImage` the one predicate (the union of the four); `NumericRenderer.StorageFormOf` answers the
same for an item where no place exists (`MoveEmitter.ConvertSource`, the no-value seed of `ValueInitializer`). The `native`
argument carries the one real difference the sites had: the arithmetic store narrows only the native carrier. The sibling
sweep (`grep -rnE "NumFormatImage(Float)?\("` over CodeGen) found the float-or-fixed encoder choice restated in
`GroupImageCodec` three times, `OperandText.ElementaryCharacterImage` and `ValueInitializer.ElementaryValueSeed`; each calls
`NumericRenderer.ImageOfCarrier` now. `LeafCarrierWrite` keeps its own predicate: its value is the record-struct field form,
already the image for an image-stored leaf. Guard: `NumericCarrierStoreDriftTests`.

**PB6446, the constant-entry binder in four types.** `ConstantEntryBinder.cs` (1,064 lines, five jobs) is now
`ConstantEntryBinder` (declare, bind on demand, report a cycle, `ConstantOf`; about 330 lines), `ConstantOperandEvaluator` (AS
literal-1, AS arithmetic-expression-1, FROM), `ConstantLengthOperand` (LENGTH OF and BYTE-LENGTH OF with their screens) and
`IntegerOperandConstants` (`DataBinder.IntegerOperands`: the integer-n readers and the PICTURE repetition, both §2023:13.10.3
SR2's integer substitution). The VALUE operand's raw text moved beside its symbolic twin as `DataBinder.ConstantValueRawText`.
There is no forwarding facade: every caller of a moved member calls its new owner. The inventory rows that cite a moved
member cite it in its new file through three `record_verdicts.py` batches (each old anchor retired with its reason; 2023: 24
rows, 2002: 19, 1985: 3, PB6447's included; witness loss 0 unexcused, 80 retired; GAP unchanged), the three 1985 code reads
that name the integer-n readers are re-read at the branch (`code_reads.py import --replace`, 3 confirmed), and five
known-failing citations the code carried are re-keyed in the RESOLVE baseline; `binder-member-readers.json`, `string-parameter-members.json` (its ceiling 129 to 133, four members the
extract made internal, each a constant entry being defined, not a lookup), the reference-identification closed list and the
two tolerated `Binding -> Validation` pairs of `architecture-edges.json` follow too.

**PB6447, the description demand.** The four passes that complete a description now declare it (`IDescriptionCompletion`: a
composing or inheriting stage and the ahead body the hand-written copy held). `BindPipeline.DescriptionCompletion` reads them out
of `Build` in order, and `ValidateDescriptionCompletion` runs beside `ValidateDag` at startup. `CompleteDescriptionAhead`
iterates that subset, so the pass order exists once. `DescriptionDemand` (`DataBinder.Demand`) owns the state the out-of-order
binds and the ahead completion share (the entries begun, the open descriptions, the records and entries bound ahead, the
prebound groups, the pending table bounds, the subtrees completed ahead, the profiles as written). The section walk reports to
it, and `ConstantLengthOperand`, `ProcedureHeaderBinder` and `SynthesizeImpliedPicturesPass` ask it.
`DataBinder.DescriptionCompletion.cs` is gone.

**Oracle.** `python scripts/arch/compare_oracle.py --no-build` against f78e916275 reports `=== ARCH-ORACLE: DIFFERENT — 9266 of
24042 cases differ`. Every difference but four is the runtime ABI version string (36.0.0.0 to 37.0.0.0, PB6428's
`abi_pin.py bump --runtime-major` of removed public members), stamped into every program. With that string normalized, the C#
and diagnostic streams of all 24,042 cases are identical, and the four ADDED cases are this group's goldens. Each of PB3236,
PB6446 and PB6447 was measured the same way at its own checkpoint.

**Self-review and tests.** The four lenses and their findings are in the report
(`E:\COBOL-coord\scratch\reports\w20262227a-PB3236-report.md`), with the targeted test verdict lines and the gate audits.

