# PB6852 addendum 2026-12-07: the lint refuses an implementor usage (COMP-1 to COMP-5, COMP-X, COMPUTATIONAL-n)

`cobol_source.usage_issues` (called by `generate.py` `Reader._check_program` beside `storage_issues` and `collating_issues`)
refuses every data description entry whose clauses write `COMP-1`..`COMP-5`, `COMP-X` or `COMPUTATIONAL-n`. The USAGE format
names BINARY, COMPUTATIONAL, COMP, DISPLAY, INDEX and PACKED-DECIMAL and no other usage (§1985:VI.5.14.2 format; §1985:VI.5.14.3
SR3 "a USAGE clause specifying BINARY, COMPUTATIONAL, or PACKED-DECIMAL must be declared with a PICTURE", SR4 "COMP is an
abbreviation for COMPUTATIONAL"); none of the 2002, 2014 or 2023 transcriptions contains a COMP-n word (grep over `specs/`
returns nothing), so the check is edition independent: it is one reader of the entry (`_Entry.implementor_usage`, set in
`_entry` beside `usage_word`, with the name-slot operands already removed, so `INDEXED BY COMP-3` is a user word).
BINARY, COMP, COMPUTATIONAL and PACKED-DECIMAL stay allowed (they are 1985 usages); what their storage shows is
`storage_issues`'s. Self-test: `selftests/cobol_source` `case_implementor_usages_are_refused` (each of seven words, a group's
subordinate entry, the five 1985 usages not refused, a name slot, the entry's line).

## Sweep over every test of `conformance-suite/cases`

`generate.py --check` refused 6 lines in 3 tests; the other tests PB6852 names (pb430, pb5782, pb970, pb190) were already
`portable: unverified` (PB6843 finisher and storage sweep). Restored to `portable: unverified`:

| test | usage | accept |
|---|---|---|
| pb1023_write_advancing_count | COMP-3 (line 35) | 85 |
| l1_random_unseeded_first_reference | COMP-2 (lines 64-67) | 85, 2002, 2023 |
| pb3538_unbounded_operand_products | COMP-5 (line 38) | 2002, 2014, 2023 |

`baselines/gnucobol.json` drops the 85 entries of the first two (pb3538 is not an 85 test). `measurements/gnucobol.json`: the
recorded causes of pb1023 and pb430 (a compile stop on COMP-3, not the 1985 rules cited) become `non-portable-test`.
`coverage.py --record --edition 85` re-recorded the two changed tests' points. Not found by the sweep: a test accepted at 85
whose usage is a 2002 or later usage (FLOAT-*, BINARY-CHAR, NATIONAL); the lint is not edition aware and a test accepted
from 2002 on may legitimately use them, so no arm was added.

`suite_status --edition 85`: before the change the generator is RED on the 6 lines (no figure); after,
`SUITE 85: INCOMPLETE - rows 784 - points 1006 - NIST 6651 - second compiler 7 - transcription 0`, the 85 suite two tests
smaller (2395 tests in the suites over all editions after the sweep).
