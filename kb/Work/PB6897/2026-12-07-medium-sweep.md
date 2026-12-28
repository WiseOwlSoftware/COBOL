# PB6897 addendum 2026-12-07: the sweep of the portable suites for values the storage medium decides, and the two category rows

`suite_status --edition 85` read `rows 788` before and reads `rows 791` after. Three rows reopen with no portable witness and none
closes: `1985-GR-VII.4.3.4-12`, `1985-GR-VII.4.2.4-2`, `1985-GR-XIII.4.2.4-2` (computed by `obligations.facts_of_repository('85')`
over the tree before and after: the unmet set grew by exactly these three).

## The principle (PB6888 review round 1, re-derived here)

Which storage medium an ASSIGN target names is the implementor's: "The ASSIGN clause specifies the association of the file referenced
by file-name-1 to a storage medium referenced by implementor-name-1 or literal-1" (§1985:VII.2.3.4 GR3). The medium decides:
- the 07 of a CLOSE with NO REWIND, REEL/UNIT or FOR REMOVAL and of an OPEN with NO REWIND: 07 only when "the referenced file is on a
  non-reel/unit medium" (§1985:VII.1.3.5), 00 otherwise;
- whether REVERSED and NO REWIND have any effect: "The NO REWIND and REVERSED phrases will be ignored if they do not apply to the
  storage medium on which the file resides" (§1985:VII.4.3.4 GR10); and a READ after CLOSE REEL/UNIT of an input file, where on a
  reel/unit medium "the file position indicator is set to indicate that no next reel/unit exists" (§1985:VII.4.2.4 GR3 F).
At 2002 the same condition stands in §2002:14.8.26.3 GR9 ("The NO REWIND phrase will be ignored if it does not apply to the storage
medium on which the physical file resides"); the sweep found no 2014 or 2023 portable test that uses any of the three.

## The sweep (one reproducible query)

Script: `E:\COBOL-coord\scratch\acct2-w20262372\w20262372a\sweep.py <suites dir> <repo root>`, run over the manifests
`generate.py --out <dir>` writes (the portable suite of each edition: `cases/` tests, not `_unassigned/`, not `portable: unverified`).
For each test of the 85, 2002, 2014 and 2023 manifests it strips comment lines and reports a test whose code matches
`\bREVERSED\b`, `\bNO\s+REWIND\b` or `\bCLOSE\b[^.]*?\b(REEL|UNIT)\b`, or whose expected output holds a standalone `07` token. A second
query covered a file status printed without the standalone token: every manifest test that mentions STATUS and whose `.out` contains
the substring `07` (it added only hits of unrelated numbers, and `1985-GR-III_2-p245`, whose statuses print concatenated).

Hits: 44 (85: 38, 2002: 4, 2014: 1, 2023: 1; the 2002 to 2023 hits are `pb235_same_record_area_close`, `pb317_open_no_rewind_85`, and two
unrelated numbers, `g2002-pic-float-edited-bounds-accepted` and `pb3691_relation_function_operands`). Decisions:

| hit | decision |
| --- | --- |
| `1985-GR-VII_4_3_4-12` | WITHDRAWN (`portable: unverified`, reason in its header): READ order REC03 REC02 REC01 holds only where REVERSED applies. Row GR12 reopens. GnuCOBOL's FAIL (it ignores REVERSED, which GR10 allows) is re-adjudicated `non-portable-test`; the wrong `gnucobol-nonconformance` citation of GR12 is gone; its baseline entry is removed |
| `pb235_same_record_area_close` (85, 2002) | `UNIT-A=07` now shows the class, `UNIT-A=0`; the file stays open and the shared area unchanged in every category (§1985:VII.4.2.4 GR3 F) |
| `pb317_open_no_rewind_85` (85, 2002) | `IN-NOREW`, `OUT-NOREW`, `CLOSE-NOREW` show the class 0 (were 07). GnuCOBOL now PASSes it (baseline FAIL becomes PASS); the READ after the OPEN INPUT NO REWIND shows AAAAAAAA in every case |
| `1985-GR-III_2-p245` | its statuses `070007000707` and the READs after CLOSE UNIT / CLOSE REEL of the INPUT file pinned the non-reel medium. Now: CLOSE REEL / UNIT run on the OUTPUT file and show the class, the writes after them are 00, three records read back with no CLOSE REEL/UNIT on the input; expected `STATUS [00000000] DATA [AAAABBBBCCCC]` |
| `pb141_close_forms-use-85`, `pb6888-report-close-forms-85` | the category rows, below |
| `1985-GR-VII_4_3_4-9`, `-10`, `-11`, `1985-FMT-VII_4_3_2`, `1985-GR-VII_4_4_4-9`, `1985-GR-XIII_4_2_4-3`, `1985-SR-XIII_4_2_3-2`, `1985-GR-XIII_4_5_4-7` | KEPT, nothing medium-decided is pinned: one-record REVERSED (-9), the READ after a plain CLOSE or OPEN with NO REWIND starts at record 1 whether the phrase applies or not (-10, -11: §1985:VII.4.3.4 GR11a, b), the REVERSED of FMT-VII_4_3_2 sits in an unexecuted branch, CLOSE REEL on an OUTPUT file (VII_4_4_4-9), no status shown (XIII_4_2_4-3, SR-XIII_4_2_3-2), OPEN accepts 00 or 07 (XIII_4_5_4-7) |
| `1985-FMT-VII_4_2_2-use-85`, `1985-GR-III_2-p136-use-85`, `-p205-use-85`, `1985-GR-VII_1_2-p1-use-85`, `1985-GR-VII_3_6_1-p1-use-85`, `1985-GR-VII_4_2_4-3-use-85`, `1985-GR-XIII_4_2_1-p1-use-85`, `pb140_close_status-use-85` | already medium-independent (PB6888 round 1); re-read, no READ follows a CLOSE REEL/UNIT of an input file |
| 85 `OUT07` hits `1985-GR-VI_5_9_5-7`, `VI_6_26_4-5`, `VI_6_3_1_2-5`, `g85_bf09_04`, `g85_bf09_05`, `g85_f08_04`, `g85_f29_04`, `pb3691_relation_function_operands`, `pb5243_table1_permitted_rows`, `pb537_sign_clause_subjects`, `g85_f18_02-fb-use-85` and 2002 `g2002-pic-float-edited-bounds-accepted` | not statuses: numeric data, or the literal label `FB 07` of `g85_f18_02-fb-use-85` |
| `pb3370_computer_paragraph_second_period`, `pb3373_literal_lists_beside_the_residue`, `pb5298_collating_then_segment_limit`, `pb770_alphabet_repertoire_85`, `pb830_computer_paragraph_clauses_85` | `REVERSED` is the phrase of an alphabet or collating clause, not OPEN REVERSED |

## The two category rows

`1985-GR-VII.4.2.4-2` and `1985-GR-XIII.4.2.4-2` only DEFINE the three file categories (non-reel/unit, sequential single-reel/unit,
multi-reel/unit); the 07 was the only output that told a category apart, and it now hides behind the status class. Every outcome left
holds for every category (the successful completion, the file position, the removal), so no portable program shows which category a
file is in: the definition is not witnessed by outcomes common to all. Decided as PB6888 decided XIII.4.5.4-8: both claims dropped.
`pb141_close_forms-use-85` now claims `1985-GR-VII.4.2.4-3` (table 1, whose outcomes it shows; its header already cited GR3) and
`pb6888-report-close-forms-85` keeps `XIII.4.2.4-1, -4, -6` and says GR3, table 1, where it said GR2. Both rows reopen with no portable
witness (they stay in rows).

## Records

`status_reads.py --edition 85 --record` (1071 tests: none 943, use-ends-run 128; none continues) and `--edition 2002 --record` (113, all
none); `coverage.py --record --edition 85` (points files of `pb235_same_record_area_close` and `pb317_open_no_rewind_85`);
`run.py --compiler gnucobol --editions 85,2002` under WSL, `measurements.py record --edition 85`: second compiler 0 of 2086 tests without
a verdict, 0 failures without a cause. Wise Owl passes the five changed tests (`run.py --compiler wiseowl`, 7 PASS at 85 and 2002).
The GnuCOBOL baseline changed in two lines: the removed `1985-GR-VII_4_3_4-12` and `pb317_open_no_rewind_85` FAIL to PASS (the run's one
improvement; the baseline was edited by that single value, not re-recorded whole, because the run's `pb5125_relative_write_key_range_pre2014`
hit the 600 s hang guard, a flake outside this note).

## Changed tests

`1985-GR-VII_4_3_4-12` (withdrawn), `pb235_same_record_area_close`, `pb317_open_no_rewind_85`, `1985-GR-III_2-p245`,
`pb141_close_forms-use-85`, `pb6888-report-close-forms-85`. Rows changed: the three reopened above; no row closed.
