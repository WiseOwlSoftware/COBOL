**2026-12-13, branch review round 1 of `train-20261213T215409Z` (findings R1-1, R1-2, R1-3): the whole-item plan's rationale corrected, the elementary dynamic-length record description entry it provides documented and witnessed, and its CODE-SET paths tested.**

**R1-1 (rationale).** FORMAT CHARACTER selects class alphabetic, alphanumeric, national and display boolean items (§2023:13.18.24.4 GR4), so a reference-modified operand
and an elementary dynamic-length item ARE formatted. One step over the whole image is right because this implementation's representation of such an item is the item
itself (GR10; Annex A.1 item 84 (e)): an alphanumeric item's characters through the CODE-SET alphabet, a national item's byte pairs. Corrected in `RecordPlans.IsWholeItem`,
`RecordPlan.WholeItem`, `RecordStepKind.Raw` (which called a national item unselected, GR7), the `RecordFormat` remarks, A.4.8, A.1 item 84 (which still said a record-less
FORMAT file is refused and named a retired path), `format_record_less_reference_modified_operand` and `RecordFormatTests`.

**R1-2 (record description entry).** `RecordPlans.IsWholeItem` serves every entry, so an FD whose one record description entry is an elementary dynamic-length item
(`01 R PIC X DYNAMIC LENGTH LIMIT 40.`) is provided: each record is the item at its current length. No SELECT WHEN can stand beside it (§2023:13.16.3 SR18 permits no
SELECT WHEN clause with DYNAMIC LENGTH; §2023:13.18.24.3 SR1 asks one of every entry when there are two), so the "beside a fixed record" scenario cannot be written.
A.4.8 lists it under Provided and keeps a group holding a dynamic-length item under Not provided. Witness: `format_record_dynamic_length_item` (alphanumeric and national, three lengths, READ and READ INTO).

**R1-3 (I11).** `format_record_less_slice_code_set_statuses`: a slice holding E9 hex under CODE-SET STANDARD-1, WRITE 91 (sequential) and 71 (line sequential) with nothing
written, the next WRITE 00, READ INTO a slice restored, AT END with the phrase 10, the READ after it 46. `format_record_less_slice_code_set_declarative`: run-time bounds,
the same 91 and an AT END with no phrase both through a USE AFTER STANDARD ERROR procedure. Unit: `RecordFormatTests.ByStatementOperand_AWholeItemEntry_UnderACodeSet_IsConvertedRestoredAndRefusedLikeAnyCharacterItem`.
