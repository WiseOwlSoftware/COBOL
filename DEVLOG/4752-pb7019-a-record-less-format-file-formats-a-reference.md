## Entry 4752 — 2026-12-13 15:49 PST — PB7019: a record-less FORMAT file formats a reference-modified operand and a GLOBAL file's outside count; the SORT/MERGE transfer stays refused by decision; PB7021: OO diagnostics name a class, an interface and a method as written

### PB7019: a record-less FORMAT file formats a reference-modified operand and a GLOBAL file's outside count; the SORT/MERGE transfer stays refused by decision

PB5578 left three operand shapes of a FORMAT file with no record description entry refused by name (COBOL7344). Re-probe on this tree before the change: all three witnesses (`format_record_less_reference_modified_operand`, `format_record_less_global_outside_count`, `format_record_less_sort_transfer`) drew COBOL7344.

**Reference-modified operand (GR2 c; §2023:8.4.3.3.4 GR5, GR6).** The slice is "a unique data item", "an elementary data item" of identifier-1's class, category and usage with numeric categories alphanumeric (national under usage national), so the entry GR2 c selects is an elementary character item of the slice's length. `SequentialIoBinder.FormatEntryOf` builds that entry for a READ INTO operand (the WRITE FROM side already holds the slice in a dynamic-length temporary); `RecordPlans.IsWholeItem` plans any elementary dynamic-length alphanumeric or national item as one step over the whole record (`RecordPlan.WholeItem`, new, public API), which FORMAT CHARACTER selects (GR4) and this implementation represents as the item itself (GR10, A.1 item 84: an alphanumeric item's characters through the CODE-SET alphabet, a national item's byte pairs). Constant and run-time bounds are one case. After: `run_probe.py --std 2002` writes `BCD`, `CDE`, `12L` and national `XY` records and reads them back through slices (`[BCD.....]`, `[BCDCDE..]`, `[12LCDE..]`, `[..XY]`). A slice of a usage bit item stays refused (`format_record_less_bit_slice`).

**GLOBAL file, count outside the entry.** The file's one registration cannot read another program's item. The statement that names the entry now reads the count in its own program and tells the connector (`CobolFile.NameOperandOutsideCount`; `RecordFormat.ToExternal(operandOutsideCount)`); a by-statement plan carries no reader of it, and `OperandEntryKey` no longer names the registering program's type. The golden writes three occurrences from a contained program: `[+007+007+007        ]`.

**SORT or MERGE USING/GIVING: decision, refusal kept.** §2023:14.9.40.4 GR12b and GR15b (MERGE GR7b, GR12b) make the transfer an implicit READ without INTO and WRITE without FROM, so GR2 c selects no entry for it. The refusal's message now cites those rules; the decision is recorded in `kb/Work/PB7019.md`.

Goldens: `format_record_less_reference_modified_operand` and `format_record_less_global_outside_count` are now positive (accept 2002, 2014, 2023, `.out` computed from the rules); new refusal `format_record_less_bit_slice`; the two retired `diagnostics/*.json` removed. Unit tests: `RecordFormatTests.ByStatementOperand_AWholeItemEntry_...` (two) and `..._OutsideCountNamedByTheStatement_...`. Inventory rows `GR-13.18.24.4-2` and `2002-GR-13.16.22.3-2` restated (record_verdicts batches, witnesses added; both were already CONFORMS). `docs/conformance/5/A.4.8.md` "Not provided" updated. Re-recorded files: `runtime-member-names.txt` (two members added), `PublicAPI.Unshipped.txt`.

**Review round 1.** The whole-item rationale had said FORMAT does not format these items; GR4 selects them, and the one-step plan holds because their representation is the item itself (GR10), so the rationale is corrected in the code, A.4.8, A.1 item 84 (which also still called a record-less FORMAT file refused) and the goldens. `IsWholeItem` also provides an FD whose one record description entry is an elementary dynamic-length item (no SELECT WHEN can be beside it, §2023:13.16.3 SR18); A.4.8 now lists it and `format_record_dynamic_length_item` witnesses it at 2014 and 2023 (`[ABC] 000000003`, `[DEFGHIJ] 000000007`, `[K] 000000001`, national `[WXY] 000000006`). The CODE-SET paths of a slice are witnessed by `format_record_less_slice_code_set_statuses` (91, 71, 00, restored READ, AT END 10, then 46) and `format_record_less_slice_code_set_declarative` (91 and AT END 10 through a USE procedure), and by a unit test of the whole-item conversion, restoration and refusal. Answers: `kb/Work/PB7019/2026-12-13-review-r1-whole-item.md`.

### PB7021: OO diagnostics name a class, an interface and a method as written

**The mechanism.** PB6176 gave data items, files and procedure-names a written spelling beside the comparison key, so a
diagnostic at `--std 2002` no longer prints the private-use stand-in the lexer holds for a letter 2002's Annex D does not
fold (U+10A0, §2002:8.1.2.1 GR4c). Its sweep left one OO message, `OoConformance.ReturningCircularity`. The re-probe showed
the mechanism is wider: no OO symbol carried a written spelling, so every OO message that named a class, an interface or a
method printed the key.

**Re-probe (this build, `--std 2002`).** The circularity refusal (COBOL0841) printed `references 'I<U+E1D4>CIRC'`. The
implements arm (COBOL0841), the override arm (COBOL0829), INVOKE's USING-count refusal (COBOL0828) and its typed-receiver
refusal (COBOL0825), the duplicate-method refusal (COBOL0822) and the PROPERTY subject refusal (COBOL2563) printed the
stand-in too.

**The fix.** The OO symbols carry PB6176's shape: a `WrittenName` (`CobolWordRule.WrittenSpelling` of the CLASS-ID,
INTERFACE-ID or METHOD-ID word) and a derived `DisplayName` (`WrittenName ?? Name`). An accessor's `DisplayName` is the
roster name formed from the written property-name, and a PROPERTY clause's generated accessor takes its subject's written
data-name as its `WrittenName`, so `SourceName` prints `GET PROPERTY` with the written name. A symbol this group did not
write (BASE, an imported class) prints its name. `ReturningCircularity` compares table keys, so it prints through `ObjectClassNames.DisplayNameOf`. The
class, interface and method interpolations in `OoConformance`, `OoClassTableBuilder`, `OverrideResolver`, `OoDriver`,
`OoDataBinder` and `OoBinder` read the display names. The comparisons still read `Name`.

**Goldens.** `OoNameWrittenTextTests` covers the circularity arm, the implements, override and INVOKE arms, and the
duplicate-method and PROPERTY arms at 2002, 2014 and 2023. Each asserts the written text and that no stand-in reached a
diagnostic. The conformance case `wiseowl/cases/9.3.7.1.2@2002-Conformance-between-interfaces/pb7021-returning-circularity-names-as-written`
is refused at 2002, 2014 and 2023 and expects the written names.

**Rows.** None. This is a diagnostic-text defect, and the refusals were already correct.

**Not reached.** An object-reference description carries only its key (`ObjectRefDescriptor.Name`, the run time's
`ObjectReferenceOperand.Name`), and the SET table's refusals (COBOL0867) print it. Fixing that changes the run time's public
surface, so the report leaves it as a lead.

