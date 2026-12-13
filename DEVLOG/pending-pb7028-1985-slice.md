## 1985 suite slice III and IV: twenty new 85-only tests

kb/Work PB7028 (the glossary's rules and the overall language concepts). After merging the combined branch the slice's share was 64 rows
(plus 26 residue rows of PB7024), 17 points and 828 NIST units; this change adds twenty accepted, portable, 85-only tests (the earlier seven were
already on main) in 20 case folders, each with its expected output derived from `specs/ANSI_COBOL_1985.md` before any run and each citation checked with
`cite.py`: glossary words (data-name, implementor-name, key word, merge file, printable item, segment-number, top margin by LINAGE), the words of a
general format, the quotation mark as a separator, the user-defined word sets and the system-name sets, literals and figurative constants, level-numbers, storage
boundaries, subscripting, reference modification, function-identifiers, identifiers, uniqueness of reference, the external switch, statements and sentences, the
conditional phrases of CALL and RECEIVE, the Identification paragraphs, execution order with declaratives, the level indicators in area A and the reserved
words in their formats.

Validation ran in two batches (12 and 15 tests, counting the batch that held a late addition). WiseOwl passed every test; GnuCOBOL 3.2.0 under WSL
passed 24 of 27 and failed three, each recorded as `gnucobol-nonconformance` with its citation: `pb7028_call_conditional_phrases_85` (cobc runs
NOT ON EXCEPTION after ON EXCEPTION, §1985:X.5.2.4 GR3a), `pb7028_reference_modifier_forms_85` (cobc refuses a reference modifier on FUNCTION MAX of
alphanumeric arguments, §1985:IV.4.3.8.3.3 SR2), `pb7028_subscript_forms_85` (cobc has no ALL subscript at -std=cobol85, §1985:IV.4.3.8.2.3 SR7). The status
readings of the four tests that do file input-output were recorded for the new tests only, merged into `wiseowl/status-reads/85.json`.

`suite_status.py --edition 85`: rows 186 to 125 (this slice 80 to 3), NIST 2120 to 1509, points 522 unchanged, second compiler 0.

What stays owed and why is in `kb/Work/PB7028/2026-12-12-slice-result.md`: the three library-name rows (the generator refuses a library folder in `cases/`;
a test of them was written, passed on WiseOwl and was withdrawn), the 17 points (`coverage.py` credits no IV.4.3.8.2.2 point for a one-subscript reference and
no function-with-reference-modifier point), and the behaviour read of the NIST units.
