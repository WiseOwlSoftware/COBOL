## PB7142 addendum (2026-12-13): a cleared test that writes an implementor-name is withdrawn from the portable suite

kb/Work PB7024's refuter of `1985-SR-VII.2.8.3-1` found, as a side finding, that the cleared
`cases/VII.2.8@1985-RECORD-DELIMITER/w85_pb292_record_delimiter_witness` is not portable. The review of the PB7024 landing
(lead R1-1) asked for that finding to be tracked. The test writes two clauses no conforming implementation is bound to
accept:
- `RECORD DELIMITER IS BINARY-SEQUENTIAL`, Wise Owl's own implementor-name (§1985:C.2 item 12);
- `STANDARD-1`, a tape element an implementation without tapes need not implement (§1985:I.1.5.2.5.1).

GnuCOBOL 3.2.0 records the test NOT APPLICABLE.

It is withdrawn: `portable: unverified`, with a `kb/Work PB7142: NOT PORTABLE.` line giving the reason. Its status
reading and its GnuCOBOL baseline entry are re-recorded away. Its four rows (1985-FMT-VII.2.8.2, 1985-GR-VII.2.8.4-2,
-4, -5) lose their portable witness. A refuter ruled them (`conformance-suite/implementor-only-refutations/pb7142.jsonl`):
- **FMT-VII.2.8.2, GR-VII.2.8.4-2 and -5 are UPHELD as implementor-only**, because each has an effect only when a clause
  is written, and no clause is portable. The withdrawn test, accepted at 85, now pins them, and they are entered in
  `implementor-only.json`.
- **GR-VII.2.8.4-4 is OVERTURNED.** It governs a file with no clause, whose length method is the implementor's (GR4), but
  GR1 keeps any method out of the record area and size, and READ reports the length read (§1985:VII.3.8.4 GR11). So the
  lengths written are the lengths read. The new portable test `w85_pb7142_rd_absent_lengths_read_back` shows it.
  Wise Owl and GnuCOBOL 3.2 print the same four lines.

A sibling sweep (rule 4) is the rest of this note's own fix: a cleared 85 test whose text names an implementor-name or a
hardware-dependent element is the same defect.

The sweep's candidates, measured on 2026-12-13. These are cleared tests accepting 85 whose code (comments excluded)
writes a Wise Owl implementor-name. Each needs its own reading, because some use the spelling as a user word, which 1985
allows (none of these is a 1985 reserved word):
- `BINARY-SEQUENTIAL`: `12.4.5.11-RECORD-DELIMITER/pb292_record_delimiter_witness` (the twin of the withdrawn test).
- `LINE-SEQUENTIAL`: `VII.4.4@1985-READ-STATEMENT/pb5903_line_delimited_length_conflict_85` and three tests in
  `VII.4.7@1985-WRITE-STATEMENT` (`pb5914_line_delimited_advancing_keeps_size_85`,
  `pb5984_line_delimited_advancing_one_record_per_write_85`, `pb5984_line_delimited_linage_one_record_per_write_85`).
- `SYSOUT`: `IV.6.2@1985-ENVIRONMENT-DIVISION/1985-GR-IV_6_2_1-p1`, `_unassigned/pb845_national_bit_user_words`.
- `SYSIN`: `VI.6.5@1985-ACCEPT-STATEMENT/g85_z05`, `VI.6.5@1985-ACCEPT-STATEMENT/pb7030_accept_from_mnemonic_85`.
- `CONSOLE`: `IV.4.2.2.1@1985-COBOL-Words/1985-GR-IV_4_2_2_1_2-1`, `VI.6.5@1985-ACCEPT-STATEMENT/1985-FMT-VI_6_5_2`,
  `_unassigned/pb301_screen_words_as_user_words_85`.

**The candidates judged (adjudicator, 2026-12-13; verdicts kept in the follow-up branch's evidence).** All 12 are NOT
PORTABLE. Each writes the spelling as an implementor-name, never as a user word: in a SPECIAL-NAMES entry
`implementor-name IS mnemonic-name`, or in `RECORD DELIMITER IS implementor-name` (§1985:C.2 items 12 and 53). None is
already withdrawn. GnuCOBOL 3.2.0 refuses a SPECIAL-NAMES name it does not define (`invalid system-name`). It gives
LINE-SEQUENTIAL its own length method, so `pb5903_line_delimited_length_conflict_85` prints different statuses there.
What each withdrawal costs, and the repair:
- **1985-GR-VII.2.8.4-1 loses every portable witness** (pb5903, pb5914 and both pb5984 tests). It is not implementor-only:
  GR1 governs whatever method is in force, including the default. **Repair:** rewrite pb5903 and the LINAGE pb5984 test
  with no RECORD DELIMITER clause, keeping the expected output, as `w85_pb7142_rd_absent_lengths_read_back` does for GR4.
  The LINAGE rewrite also restores **1985-GR-VII.3.7.4-9**, which no other test names.
- `1985-GR-IV_6_2_1-p1` (an unused `SYSOUT IS OUT-DEV`): **repair** by deleting the entry.
- `pb845_national_bit_user_words` and `pb301_screen_words_as_user_words_85`: **repair** by making NATIONAL and CRT data-names,
  not mnemonic-names.
- `g85_z05`, `pb7030_accept_from_mnemonic_85` (ACCEPT FROM a SYSIN mnemonic) and `1985-FMT-VI_6_5_2` (a CONSOLE mnemonic):
  the FROM mnemonic-name arm can be reached only through an implementor-name. **Ruling candidates:** 1985-SR-VI.6.5.3-1,
  following the upheld GR-VII.2.8.4-6 argument, and the FROM mnemonic-name arm of 1985-FMT-VI.6.5.2. Its DATE, DAY,
  DAY-OF-WEEK and TIME arms are portable.
- `1985-GR-IV_4_2_2_1_2-1` (CONSOLE and the computer-name MY-COMPUTER-2): **ruling candidates** 1985-GR-IV.4.2.2.1.2-1 and
  -2, because every witness has to write a system-name.
- `pb292_record_delimiter_witness` accepts 85, but all its rows are 2023 rows. It is not portable at any edition.

The repairs and rulings follow, after account 1's integration 2 lands, because they write the 1985 records.
