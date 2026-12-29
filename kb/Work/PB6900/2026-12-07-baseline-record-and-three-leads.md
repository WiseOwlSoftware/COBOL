# PB6900 addendum 2026-12-07: the baseline is recorded by the tool, pb5125 leaves the portable suite, two 2002 legs cite 2002

## 1. The GnuCOBOL baseline (R1-1)

**Why the tool could not do the job.** `generate.py` refused the whole tree while `baselines/gnucobol.json` named a test the
85 suite no longer held (`1985-GR-VII_4_3_4-12`, withdrawn by PB6897), and wrote no `suites/`; `run.py --record-baseline`
reads `suites/`, and `measurements.py record` required the generator to pass, so neither could run: the only way out was the
hand edit PB6897 made. Reproduced on this tree with `pb5125_relative_write_key_range_pre2014` (withdrawn below):
`generate.py` printed `REFUSED baselines/gnucobol.json:1: 85 pb5125_relative_write_key_range_pre2014: no test of the 85 suite has this id`
and wrote nothing.

**Fix, at the root.** A record naming a test the tree no longer holds says nothing wrong about the tests: only the record is
out of date, and the recorders are what bring it up to date. `config.stale_records` (baselines) and
`measurements.stale_records` (measurements) now carry that check, apart from `check_tree`; `generate()` collects them in
`Reader.stale`, prints them, writes the suites and returns RED (1) after writing, so `generate.py --check` and the gate audit
stay RED and `run.py --record-baseline` and `measurements.py record` (and `obligations.facts_of_repository`, whose counts a stale
record leaves true) test `reader.refusals` instead of the return code. Self-tests: `generate.py --self-test` (a stale
measurement is reported, the tree is RED, no refusal, the suites are written) and `run.py --self-test` (a baseline naming a
withdrawn test is a stale record and no problem of the tree).

**Recording.** `python3 conformance-suite/harness/run.py --compiler gnucobol --record-baseline --jobs 24` in WSL (Ubuntu,
cobc (GnuCOBOL) 3.2.0), the whole run: `2846 test(s) at 4 edition(s): PASS 1977 · FAIL 663 · NOT APPLICABLE 185 · NO VERDICT 21`.
Entries per edition, before to after: 85 2240 to 2242, **2002 6 to 269** (the 270 accepted-and-cleared 2002 tests less the
withdrawn pb5125 pre2014), 2014 6 to 156, 2023 6 to 179 (NOT APPLICABLE: the profile has no 2023). The run's CHANGES: 589 `new`
(2002/2014/2023 tests never recorded; at 85 three added since the 85 record: `gl2m2_copy_resultant_spacing_85`,
`pb3390_integer_lists_beside_the_residue`, `pb655_post85_words_user_words`, all PASS), two improvements (`read-previous-after-open-indexed`
FAIL to PASS at 2002 and at 2014: the second improvement PB6897's addendum missed), and one `not-run`
(`pb5125_relative_write_key_range_pre2014`, withdrawn). No regression, and the 17 NO VERDICT of 85 are the same 17 as before.

**The history sweep.** The 85 record's last tool write before PB6897 was PB6888's (`15f8032f94`); since then the file changed
only by PB6897's hand edit (`b0ba71b243`: `1985-GR-VII_4_3_4-12` dropped, `pb317_open_no_rewind_85` FAIL to PASS). The tool's
whole-run output agrees with both: the 85 record differs from the file before this change in exactly the four entries above
(three new, one withdrawn), so no other hand edit survives and none disagrees with a run.

`measurements.py record --edition 85` and `--edition 2002` then ran over the results of the tests of each edition's population
(`res-pop.json`, the whole run's `results.json` cut to the population ids the tool itself computes: the tool refuses a result
outside the population): 85 `RECORDED` with 2086 of 2086 tests (PASS 1539 · FAIL 526 · NOT APPLICABLE 7 · NO VERDICT 14, 540 bucketed:
no change to the 85 record), 2002 11 of 646 (PASS 3 · FAIL 8, the 8 `unclassified`: a Stage 2 adjudication of the 2002 population
is not this note's, see the leads in the report). `suite_status --edition 85` before and after: `rows 791 · points 1006 · NIST 6651 ·
second compiler 0 · transcription 0` (unchanged: pb5125 pre2014's rows keep their other witnesses).

## 2. `pb5125_relative_write_key_range_pre2014` (R1-2)

Decided by the test's purpose. Its observable is the key-range boundary: a WRITE with key 2 147 483 648 answers 24 and the
INVALID KEY branch. The boundary is the implementor's: "The implementor specifies the manner in which these boundaries are
defined" (§1985:VIII.1.3.4, I-O Status = 24; §2002:14.8.47.3 GR29b, cite.py --check, states the same condition), so the key
that lies beyond it is Wise Owl's DOC-A.1-107 value, and the test is not portable. No portable test reaches the rule: any key
named is accepted by a processor whose boundary is higher. Measured on cobc 3.2.0 (`-std=cobol2002`, scratch `pb5125-run.log`):
`K3=00 VALID`, `ABOVE=00 VALID HIGH`, `ZERO=24 INVALID ZERO`, `READ1=00 3 THRE`, `READ2=00`, a 25 769 803 776-byte `pb5125a.dat`,
10 min 33 s: GnuCOBOL accepts the key, which the text allows. So the test is marked `portable: unverified` with its reason
(the sibling declarative and 2002 tests already are), no per-test guard exists, and the second compiler never runs it; Wise Owl
still runs it (accepted at 85 and 2002, `wiseowl` verdicts unchanged) and its key-range witnesses stay
(`pb5125_relative_write_key_range` at 2014/2023, the `_declarative` and `_file_status_2002` tests). No `upstream` note:
GnuCOBOL does not depart from the text.

## 3. The 2002 legs (R1-3)

`pb317_open_no_rewind_85` and `pb235_same_record_area_close` (the only two tests accepting 2002 that cite §1985:VII.2.3.4 GR3;
sweep: `grep -rl "VII.2.3.4 GR3" conformance-suite/cases` lists 11 files, the other nine accept 85 alone) now cite §2002:12.3.4.2 SR5
beside it (cite.py --check: "The meaning and rules for the allowable specification of device-name-1 and the value of literal-1 are
defined by the implementor"). `pb317_open_no_rewind_85.cob`'s older paragraph said the expected values are '07'; it now says '07' is
Wise Owl's own answer and the `.out` shows its class, 0.
