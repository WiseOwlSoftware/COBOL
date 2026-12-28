## PB7142 addendum (2026-12-14): the 173 cleared tests recorded `non-portable-test`, decided

`generate.py --check` now refuses a cleared test whose recorded GnuCOBOL cause, at an edition the test is cleared at, is
`non-portable-test` (`measurements.cleared_non_portable`). At this tree it named 173 tests, all accepting 85 only (the
original count was 175). Each was read from its program and its GnuCOBOL run, and decided:

- **159 withdrawn** (`portable: unverified` and a `*> NOT PORTABLE:` line citing the clause). The generator's withdrawal
  guard (`WITHDRAWN`) now also reads that id-less form, so `clear.py` cannot put one back without a decision.
- **13 re-caused** to `gnucobol-nonconformance`, each with the rule the compiler's run breaks, written through
  `measurements.write`. GnuCOBOL 3.2.0 prints `COMMUNICATION SECTION is not implemented` and ignores the section's items,
  so a CD record shows blanks where the standard gives the stored values. The Communication module is optional
  (§1985:I.1.5.1), so the omission is not a defect of GnuCOBOL's conformance claim; the cause is the nearest of the three
  the record admits, and the test is portable because it executes no Communication statement.
- **1 repaired**: `pb421_move_general_formats` displayed a receiving item no statement stores into, which GnuCOBOL leaves
  as NUL bytes and Wise Owl as spaces; the standard gives it no initial value. `F9` now has `VALUE SPACES`, and the
  GnuCOBOL record shows the test passing.

By group (clause cited in each test; each checked with `cite.py --check`):

| Group | Tests | Clause |
|---|---|---|
| Executes SEND, RECEIVE, ENABLE, DISABLE, PURGE or ACCEPT MESSAGE COUNT against queues, destinations or terminals the MCS must have defined (many seed Wise Owl's `mcs.json` from the program) | 99 | §1985:XIV.2.2.4 GR4 |
| USE FOR DEBUGGING output, which needs the object time switch on | 40 | §1985:XV.1.3.4 p1 |
| CD tests whose expected lines assume the MCS did not schedule the program | 2 | §1985:XIV.2.2.4 GR6 |
| ALPHABET with ordinal positions to 65536 of the native character set | 2 | §1985:VI.4.5.4 GR4d.1 |
| STOP literal-1 expected off the standard output | 3 | §1985:VI.6.24.4 GR4 |
| WRITE without ADVANCING, the print file read back | 3 | §1985:VII.4.7.4 GR16 |
| OPEN leaves record sizes unvalidated | 2 | §1985:VII.4.3.4 GR8 |
| Report writer logical record structure | 2 | §1985:C.2 item 73 |
| ACCEPT transfer size | 1 | §1985:VI.6.5.4 GR2 |
| VALUE OF consistency | 1 | §1985:VII.3.9.4 GR2 |
| Truth value of a condition that has a size error | 1 | §1985:B.2.2 item 45 |
| RERUN CLOCK-UNITS form | 1 | §1985:VII.2.12.4 GR2 |
| ASSIGN operands (a list, a figurative constant, a device name) | 2 | §1985:C.2 item 49 |

The 13 re-caused tests (portable, declaration-only Communication programs): 1985-FMT-IV_4_3_8_5_2, 1985-GR-III_2-p37,
1985-GR-IV_4_2_2_1_1-2, 1985-GR-IV_6_3_2_1-p5, 1985-GR-IV_7_4-p3, 1985-GR-X_2_4_1-1, 1985-GR-XIV_2_2_4-2, -16 and -24,
1985-SR-XIV_2_2_3-3 and -7, pb5290-cd-record-standard-data-format-size, w85_pb7035_cd_entry_legal_forms.

**Ruling candidates** (withdrawn rather than guessed; a ruling can restore a portable witness):
- The 22 Communication tests that run no `mcs.json` of their own and use a name they expect the MCS not to know (status
  20, `NOSUCHQUEUE`) or run a statement that may fail before the MCS is read (destination count 0, status 30):
  1985-GR-XIV_2_2_4-10, -13, -21, -22, -31, -33, 1985-GR-XIV_3_2_4-2 and -5, 1985-GR-XIV_3_4_4-1,
  1985-GR-XIV_3_5_4-1, -2, -4, -8, -9 and -10, 1985-GR-XIV_3_6_4-4, -7, -11 and -15, 1985-SR-XIV_2_2_3-13,
  1985-SR-XIV_3_6_3-5 and pb7033_cd_names_local_85. If the standard's status codes alone fix the outcome of an invalid
  parameter before any queue is consulted, those tests are portable, with GnuCOBOL's missing module as the cause.
- 1985-GR-XIV_2_2_4-6 and -28: the INITIAL CD items hold spaces "in all other cases" than MCS scheduling (§1985:XIV.2.2.4
  GR6); a run unit started by hand is the other case, so a ruling could make them portable.
- The print-file read-back tests (1985-GR-VII_4_7_4-16 and its two siblings): GnuCOBOL omits the line advance before the
  first record, and GR16 gives AFTER ADVANCING 1 LINE as the behaviour of an unmarked WRITE; whether the medium's form is
  free enough to make a read-back non-portable is the ruling.
- pb5587-sort-merge-assign-figurative-and-list: the format prints the ASSIGN operands as a list (§1985:XI.2.3.2), and
  GnuCOBOL rejects a two-literal list as a syntax error; C.2 item 49 leaves "the allowable content" to the implementor.

Rows that lost their only witness join the PB7024 residue; the counts are in the DEVLOG entry `pending-suite85-nonportable-causes`.
