## PB7142 addendum (2026-12-13): a cleared test that writes an implementor-name is withdrawn from the portable suite

kb/Work PB7024's refuter of `1985-SR-VII.2.8.3-1` found, as a side finding, that the cleared
`cases/VII.2.8@1985-RECORD-DELIMITER/w85_pb292_record_delimiter_witness` is not portable. The review of the PB7024 landing
(lead R1-1) asked for that finding to be tracked. The test writes two clauses no conforming implementation is bound to
accept:
- `RECORD DELIMITER IS BINARY-SEQUENTIAL`, WiseOwl's own implementor-name (§1985:C.2 item 12);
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
  WiseOwl and GnuCOBOL 3.2 print the same four lines.

A sibling sweep (rule 4) is the rest of this note's own fix: a cleared 85 test whose text names an implementor-name or a
hardware-dependent element is the same defect.

The sweep's candidates, measured on 2026-12-13. These are cleared tests accepting 85 whose code (comments excluded)
writes a WiseOwl implementor-name. Each needs its own reading, because some use the spelling as a user word, which 1985
allows (none of these is a 1985 reserved word):
- `BINARY-SEQUENTIAL`: `12.4.5.11-RECORD-DELIMITER/pb292_record_delimiter_witness` (the twin of the withdrawn test).
- `LINE-SEQUENTIAL`: `VII.4.4@1985-READ-STATEMENT/pb5903_line_delimited_length_conflict_85` and three tests in
  `VII.4.7@1985-WRITE-STATEMENT` (`pb5914_line_delimited_advancing_keeps_size_85`,
  `pb5984_line_delimited_advancing_one_record_per_write_85`, `pb5984_line_delimited_linage_one_record_per_write_85`).
- `SYSOUT`: `IV.6.2@1985-ENVIRONMENT-DIVISION/1985-GR-IV_6_2_1-p1`, `_unassigned/pb845_national_bit_user_words`.
- `SYSIN`: `VI.6.5@1985-ACCEPT-STATEMENT/g85_z05`, `VI.6.5@1985-ACCEPT-STATEMENT/pb7030_accept_from_mnemonic_85`.
- `CONSOLE`: `IV.4.2.2.1@1985-COBOL-Words/1985-GR-IV_4_2_2_1_2-1`, `VI.6.5@1985-ACCEPT-STATEMENT/1985-FMT-VI_6_5_2`,
  `_unassigned/pb301_screen_words_as_user_words_85`.
