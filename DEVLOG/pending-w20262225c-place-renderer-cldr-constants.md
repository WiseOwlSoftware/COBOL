## Group C of wave 20262225: two defects, three CLDR fixes, three PlaceRenderer unifications

Wave 20262225, group C: PB6450, PB6374, PB6426, PB6427, PB6428, PB6269, PB6272 and PB6271 land. PB3236, PB6446 and PB6447
remain open for the next link of the chain.

**PB6450, a PICTURE repetition by constant-name.** Re-probe: `01 MAX_LEN CONSTANT AS 5. 01 F1 PIC X(MAX_LEN).` and
`01 2ND-LEN CONSTANT AS 3. 01 F2 PIC X(2ND-LEN).` were refused at 2023 with COBOL2147 and COBOL1740. The repetition word
came from a hand-written `[A-Za-z][A-Za-z0-9-]*`. `ConstantEntryBinder.ExpandPicConstants` now reads every parenthesized run
through a generated regex. A run counts as a word when it has the §2023:8.3.2.1 shape (`CobolCharacterRepertoire.IsWordShape`)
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

**Self-review and tests.** The four lenses and their findings are in the report
(`E:\COBOL-coord\scratch\reports\w20262225c-PB6271-report.md`), with the targeted test verdict lines and the gate audits.
