# PB7035 - branch review round 1: which of the slice's tests are portable

The branch review of train-20261213T014516Z (round 1, `E:\COBOL-coord\scratch\review-train-20261213T014516Z.jsonl`)
found the note's step for the second compiler wrong for the Debug and Communication tests. Decided on the branch:

- **Debug (R1-1).** `w85_pb7035_debugging_all_procedures_legal_forms`, `_sections_legal_forms_names` and `_sum_counter`
  print every line past the main path from a debugging section, and whether those run is the object time switch, which
  "cannot be addressed in the program; it is controlled outside the COBOL environment" (§1985:XV.1.3.4). They are
  `portable: unverified` with a `kb/Work PB6842: NOT PORTABLE.` line, the precedent of PB6842's debugging row
  (`pb5296-debug-implicit-reference-and-skipped-store`, `1985-GR-XV_1_2-p2`). GnuCOBOL's FAIL (the switch off) is
  `non-portable-test`, not `gnucobol-nonconformance`.
- **Communication (R1-2).** The ENABLE, DISABLE, SEND and RECEIVE tests write Wise Owl's own MCS definitions file
  (`mcs.json`); the queues and terminals a CD names "must have been previously defined to the message control system
  (MCS)" (§1985:XIV.2.2.4 GR4) by the implementor's means, so they are `portable: unverified` too.
  `w85_pb7035_cd_entry_legal_forms` reaches no MCS and stays portable. All five GnuCOBOL refusals are
  `non-portable-test`, the cause the 105 earlier refusals of the same bucket carry: Communication is an optional module
  (§1985:I.1.5.2, "may include none, all, or any combination of the levels of the optional modules").
- **WHEN-COMPILED (R1-3).** The ordering of WHEN-COMPILED against CURRENT-DATE is no rule's; the comparison is removed.

The measure: the 23 rows the seven tests name (FMT and SR rows of XIV.3.2, XIV.3.3, XIV.3.5, XIV.3.6 and XV.3.2.3)
are witnessed only by accepted-uncleared tests again and count with PB7024's residue.

**Open, for the next Debug clause pass (not decided here):** 37 Debug tests are cleared portable
while `measurements/gnucobol.json` records their GnuCOBOL FAIL (bucket `output: XV.3.2@1985-USE-FOR-DEBUGGING-STATEMENT`
and its XV.2.1, VI.7 and compile siblings), most as `non-portable-test`; by the reasoning above each whose expected output comes from a debugging
section is not portable either. List: `python - ` over `measurements/gnucobol.json` 85 failures whose bucket names
`DEBUGGING` and whose test lacks `portable: unverified`.
