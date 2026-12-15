## The implementor-name candidates repaired or withdrawn (built with kb/Work PB7151)

The system-name lint PB7151 added (`cobol_source.system_name_issues`) refuses a SPECIAL-NAMES implementor-name entry,
an ALPHABET implementor code and `RECORD DELIMITER IS` an implementor-name or STANDARD-1 in a portable test. It found
every candidate of the 2026-12-13 addendum and more: each switch, device and RERUN form a cleared test wrote. Each was
judged as the addendum judged the twelve: repaired where the implementor-name was incidental, withdrawn where the
test's subject needs one. The list, with each reason, is the PB7151 addendum `kb/Work/PB7151/2026-12-13-built.md`.

What this note asked for and what was built:
- `1985-GR-IV_6_2_1-p1`: the unused `SYSOUT IS OUT-DEV` entry deleted.
- `_unassigned/pb845_national_bit_user_words` and `_unassigned/pb301_screen_words_as_user_words_85`: NATIONAL and CRT
  are data-names, not mnemonic-names. Expected outputs unchanged.
- `g85_z05`, `pb7030_accept_from_mnemonic_85` and `1985-FMT-VI_6_5_2`: withdrawn. The ruling candidates the addendum
  names (1985-SR-VI.6.5.3-1 and the FROM mnemonic-name arm of 1985-FMT-VI.6.5.2) are still open.
- `1985-GR-IV_4_2_2_1_2-1`: withdrawn. Its ruling candidates (1985-GR-IV.4.2.2.1.2-1 and -2) are still open.
- `pb292_record_delimiter_witness`: withdrawn. It was also in the 2002 and 2023 suites.
- The four LINE-SEQUENTIAL tests: withdrawn. The addendum's repair was a no-clause copy of `pb5903` and of the LINAGE
  `pb5984` test:
  - **The `pb5903` copy cannot be portable, so it was not added.** Its length conflict needs a file read under record
    sizes other than the ones it was written with. "The implementor defines which of the fixed file attributes are
    validated during the execution of the OPEN statement" (§1985:VII.4.3.4 GR8). GnuCOBOL 3.2.0 validates the record
    size and refuses the OPEN with status 39. Instead, 1985-GR-VII.2.8.4-1 is named by
    `w85_pb7142_rd_absent_lengths_read_back`, whose lengths read back as written under any method (GR1).
  - **The LINAGE copy is `w85_pb7142_rd_absent_linage_counter`**, with no read-back. How the representation of the
    printed page is kept on the medium is the implementor's (§1985:VII.4.7.4 GR16): GnuCOBOL writes blank lines for the
    advances. Its counter lines follow §1985:VII.3.7.4 GR9 and §1985:VII.4.7.4 GR18. GnuCOBOL fails it: its
    LINAGE-COUNTER is not "an unsigned integer whose size is equal to the size of integer-1" (§1985:VII.1.3.7 p1), so a
    MOVE to a one-character item gives `0`. The sibling `pb7031_linage_counter_size_85` fails on GnuCOBOL for the same
    reason (`OPEN A 00 B 000` for `OPEN A 01 B 001`). `pb1840_before_after_open_line` reads the counter the same way;
    its first difference on GnuCOBOL is an earlier line.

Still open here: fix shape item 1 (the generator refusing a cleared test whose recorded cause is `non-portable-test`)
and the 175 tests of the original measure.
