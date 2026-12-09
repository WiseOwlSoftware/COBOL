## Entry 4382 — 2026-12-04 20:42 PST — MOD and REM return the remainder whole; a 1985 key is measured against integer-4 of RECORD CONTAINS

Three notes of one wave group (20262326 A): PB6766, PB6739, PB6682.

**PB6766 (MOD and REM past 34 digits).** The review probe `MOD (AP * AP * E, A * A2)` (79-digit dividend, 62-digit divisor) stored zeros in a
31-digit receiver where the exact value's low 31 digits are 0000000099999899999999999000002. The note blamed `RenderPastWide`'s Pair arm; the
re-probe showed the first argument is past the wide form, so it is a run-time-scaled exact value, `RenderWide` answers null and the call takes the
native SDIDI arm of `RenderDec`. Both arms ran the same bodies, `ModExact` and `RemExact`, which rounded the remainder once to 34 digits. A remainder is
below the divisor's magnitude, so it can have as many digits as the divisor. Fix at the one place: `CobolIntrinsics.ModWhole` and `RemWhole` return the
exact remainder unrounded (`CobolExact`, `SdidiResult.Whole`), the rounding-mode intake is gone and `ModExact`/`RemExact` lose their callers (kept byte-identical: the stored 1985 code read 1989-AR-A.2.37.3-2 names `RemExact`, and the CODE READ LANDING audit is RED if it moves before a reader and a refuter re-read the row), and
`IntrinsicCarrierRules.NativeSdidiBodiesWithWholeResult` gains MOD and REM so the bind-time prediction still reads the SDIDI lane. Golden
`pb6766_mod_rem_past_the_wide_form` (2002, 2014, 2023; MOD, REM, floored negative MOD, truncated negative REM, each as the difference from the exact 62-digit
value, oracle Python integers) and its COBOL-85 refusal. Docs: `INTRINSICS_DESIGN.md` and the `RenderPastWide` summary.

**PB6739 (INTEGER past 77 digits).** Discharged: on this build the note's program prints +543 twice. PB6749's review R1-1 (c685f7cbbd) removed the decline in
`RenderWide` that the note describes; seven variants over negative fractional products (INTEGER, INTEGER-PART, FRACTION-PART) match exact rational arithmetic.
The witness is PB6749's `pb6749_wide_floor_work_bound`.

**PB6682 (1985 key past integer-4).** At `--std 85` an indexed file with `RECORD CONTAINS 6 TO 14` accepted a prime key at 7..10 because the minimum was taken
as the smallest MAXIMUM-sized record (§1985:VII.3.8.4 GR15, which the SORT/MERGE size comparison needs), while the WRITE stores each record at its own size,
so a 6-character record held no key and a READ answered 23. SR4's x is "the minimum record size specified for the file", the clause's integer-4 (GR14).
`FileModel.SpecifiedMinRecordSize` is that one answer (the clause's lower integer, else the descriptions' smallest); `FileControlKeyRules.BeyondMinimum`
(prime and alternate key rows) and `SortMergePhraseBinder`'s key screen (§1985:XI.4.4.3 SR4f, same words, same hole) read it. Goldens: refusal at 85 to 2023
(COBOL0863), acceptance at 85 with both record sizes read back by key, the SORT refusal (COBOL0874).

Self-review: the architecture lens found no second copy of the minimum (the three readers now ask one member); the full-code lens checked that 2002 and later
are unchanged (their `Varying.Min` is what `VaryMin` already returned); the performance lens found nothing on a hot path (compile-time members).
Targeted tests: unit 188/188 (carrier, drift and file-rule classes), conformance 30/30 for pb6766, pb6682, pb5731, pb1025.

