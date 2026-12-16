## Entry 4797 — 2026-12-15 08:23 PST — The 2002 second-compiler term counts every judged test; the 507 GnuCOBOL causes are audited; 14 more rows are framed

**Population.** `measurements.population` took only the tests that name a row of the edition's catalog, so a 1985 test placed at
2002 (`accept: [85, 2002]`) was invisible to the 2002 second-compiler term, and a flagged twin had no verdict. At the editions of
`measurements.WHOLE_POPULATION` (2002) the population is now every test of `cases/` accepted or flagged there: 3,205 tests, not
663. 85 keeps its row-based population (its line stays second compiler 0). `bucket_of` gives a flagged test that cobc accepts
the bucket `accepted-must-reject: <clause>`; before, that FAIL raised, which is why 16 verdicts were unrecordable. Self-test
`case_15` and a line in case 10 cover both.

**GnuCOBOL at 2002.** `run.py --compiler gnucobol --editions 2002` (WSL, cobc 3.2.0) over the 2,542 newly counted tests: PASS 1200,
FAIL 1299, NOT APPLICABLE 17, NO VERDICT 26; recorded. 1,325 new failures carry the cause `unclassified`, so the 2002 line's
second-compiler term is 1,325 until the triage phase adjudicates them (most are tests no compiler has cleared).

**The 507 causes.** PB7211 classified all 507 by bucket and header clause. Six read-only adjudicators read every test (program,
expected output, the 2002 rule) and decided a cause; one refuter then attacked all 507. Result: gnucobol-nonconformance 201,
non-portable-test 293, wiseowl-expectation-defect 13 (from 507 / 0 / 0). The main finding: Annex A (communications) is optional,
§2002:3.1 "An implementation may optionally provide the elements specified in Annex A, Communications facility", so cobc not
providing it is no nonconformance, and 204 tests reach it through a CD. Others depend on a report file read back byte by byte
(§2002:13.3.4.3 GR4), on the run continuing after a fatal I-O status (§2002:9.1.12), on DISPLAY of national items (§2002:B.3), or
on a locale or ORDER TABLE the implementor defines. Two cleared tests recorded non-portable were withdrawn (`portable: unverified`
and a `NOT PORTABLE:` reason, as DESIGN-conformance-suite.md §8 Stage 2 requires): g2sum07_sum_repository_intrinsic_unprefixed
and pb5575-std-arith-argument-rules.

Tests whose expectation or program the 2002 text contradicts (to correct in the triage phase, not here): format_odo_table_count_outside_record_2002,
format_odo_table_roundtrip_2002, format_record_less_external_operand_entry_2002, format_record_less_operand_entry_2002,
format_roundtrip_character_numeric_2002, format_write_longer_than_record_clause_allows, select_when_selects_record_2002 (USAGE COMP-3
is not a 2002 usage); g2-qual-linage-counter-two-fds, pb5166-linage-counter-own-entries-2002 (LINAGE-COUNTER size is the page size,
§2002:8.4.2.13.3 GR1); pb5787-linage-counter-nearest-container-2002 (§2002:8.4.1.1 qualification); pb5575-rt-std-arith-32-digit-truncation
(DISPLAY prints no decimal point); pb5677_figurative_digit_to_noninteger_2002; pb5760-release-resume-ends-sort (RESUME AT NEXT STATEMENT
continues after the RELEASE, §2002:14.8.31.3 GR2). The adjudicators also saw cobc killing itself on a long source name in two
recorded runs and a test header citing 2023 clause numbers without the edition (pb1221_report_keyword_prefixes).

**Frames and shells.** 14 rows leave `coverage.UNFRAMED` (COPY, REPLACE, the file, report and screen sections, the sort-merge, report group
and file-control entries, the validate CLASS, DEFAULT and PRESENT WHEN clauses, RETRY, the communication RECEIVE and SEND): 1,227 unframed points
before, 747 now, and the points term 2,365 before, 2,027 now, because the credit of the existing tests reaches them. `reachable.py` gains
`STRUCTURE_SHELLS` and `HEADS` (a division, section, paragraph or entry set in its program, with the header period), `ENTRY_STEMS` and
`ENTRY_SOURCE` (an operand that is a whole entry or phrase gets its source), and `render` writes the separators. `reachable.py --edition 2002
--prove`: 1,499 points cannot be earned (2,735 before); the owed ones no legal program earns, `coverage.py --edition 2002 --record`: 1,278
(2,176 before). Re-recorded: every `wiseowl/points/*.json` of both editions (the reading digest moved; 85 credit unchanged).

**Not done.** 49 `UNFRAMED` rows; the sub-format witnesses (a statement's phrase formats, e.g. INSPECT f5, PERFORM f3, are matched against whole
statements); COPY witnesses need a library text; the nightly's 2002 `coverage.py --verify` (it would be red); causes for the 1,325 new failures.
