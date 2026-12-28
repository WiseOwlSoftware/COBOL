# PB7031 progress and what remains (2026-12-12)

Eighteen accepted tests were added in the case folders `cases/VII.*@1985-*`, each deriving its expected output from
specs/ANSI_COBOL_1985.md chapter VII before it was run. Wise Owl PASS 18 of 18; GnuCOBOL 3.2.0 (cobc, WSL) PASS 14, FAIL 4
(three `gnucobol-nonconformance`, one `non-portable-test`, each recorded in `measurements/gnucobol.json`).
`suite_status.py --edition 85`: rows 682 -> 634, points 1006 -> 906, NIST 3935 -> 3862, awaiting 59 -> 111 (units whose
unmet rows are only documented non-support).

`partition.py` on this slice after the tests: rows 5 (was 51), points 10 (was 55), NIST 327 units in 79 programs (was 430).

## What still stands in the slice, and why no further test can be written in it

- **Rows with no portable witness.**
  - `1985-GR-VII.4.7.4-14` (write beyond the externally defined boundaries of a sequential file): the boundaries are the
    implementor's (§1985:VII.1.3.5 GRL2.3 b "The implementor specifies the manner in which these boundaries are defined"),
    so no portable program reaches the condition.
  - `1985-GR-VII.4.3.4-8` (a file attribute conflict makes OPEN unsuccessful): "The implementor defines which of the fixed
    file attributes are validated", so an implementor may validate none; a status-39 expectation is not portable, and the
    status a portable program may read after a 3x status is held by `status_reads.py`.
  - `1985-SR-VII.2.8.3-1`, `1985-SR-VII.2.8.3-2`, `1985-GR-VII.2.8.4-6` (RECORD DELIMITER): the only clause a program can
    write is `STANDARD-1`, whose medium "must be a magnetic tape file" (§1985:VII.2.8.3 SR2), or an implementor-name; a disk
    file cannot carry a portable test of either.
- **One point left for want of a portable form:** `1985-FMT-VII.4.2.2/f1/omit:FOR` needs `CLOSE ... REEL REMOVAL`, whose effect on a file depends on whether its medium is reel media (§1985:VII.4.2.4 GR3 items D and F), the implementor's choice (§1985:VII.2.3.3 SR3); a test that passes on both is not derivable.
- **Points the matcher cannot credit** (note-ready, see the report): `1985-FMT-VII.2.8.2` (3 points, the transcribed tree
  holds literal parentheses where the format has choice braces) and the four `omit:` points of an `alt` of two optional words
  (`[AREA] [AREAS]` in VII.2.3.2 and VII.2.9.2, `[LINE] [LINES]` in VII.4.7.2): `coverage.py` `_mark` descends an OPT whose
  body is an ALT only when something is written, and then marks `omit` for no alternative, so no program credits them.
- **NIST.** Of the 327 units, 212 wait on `1985-GR-VII.4.3.4-12` (REVERSED, PB7024 residue), 211 on `GR-VII.4.3.4-8`,
  189 on `GR-VII.4.7.4-14`, 180 on `GR-VII.4.2.4-2` (PB7024 residue), 116 on `GR-VII.1.3.5-L2.5` (PB7024 residue); the
  last three need no unit-by-unit reading until their rows are met. The Stage 4 read of unit against test is owed after those
  rows are decided.
