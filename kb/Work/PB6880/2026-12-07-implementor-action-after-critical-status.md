# PB6880 addendum 2026-12-07: the implementor's action after a critical status, the USAGE formats, and the second-compiler verdicts

## 1. The rule, and what pins it

"Certain classes of I-O status values indicate critical error conditions. These are: any that begin with the digit 3 or 4, and any
that begin with the digit 9 that the implementor defines as critical. If the value of the I-O status for an input-output operation
indicates such an error condition, the implementor determines what action is taken after the execution of any applicable USE AFTER
STANDARD EXCEPTION procedure, or if none applies, after completion of the normal input-output control system error processing"
(§1985:IX.1.3.4, the same in §1985:VII.1.3.5 and §1985:VIII.1.3.4; Annex C item 43, §1985:C.2; `cite.py --check` OK on both).
Whether the run unit goes on with the next statement, ends or does anything else is not an enumerated A.1 value, so no
`implementor-defined` section can name it (design §3.3, `implementor-defined.json` holds items 148 and 204 only). Every test whose
expected output was produced by the program going on after such a status is a pin of Wise Owl's determination (DOC-A.1-103) and is
`portable: unverified`; the header has no field for a reason, so the reason is this addendum and, for the two tests the review
named, a comment in the test.

**Decision per test.** pb6767-critical-using-open-terminates-85 (a SORT/MERGE USING OPEN ending '35') and
pb6755-merge-giving-failed-write-closes-85 (its own CLOSE of the closed GIVING file ends '42', the program goes on): unverified.
pb6755-merge-giving-failed-write-use-85 stays portable: the failed WRITE ends '21' (not critical) and the program's OPEN INPUT answers '00'. pb6755-merge-giving-failed-write-leaves-open-2002 was
already unverified.

**The sweep.** Method: for each test accepted at 85 and portable, the program's own DISPLAY statements that name a FILE STATUS item
(`scratch classify.py`, not kept in the tree) are matched, as patterns, against every line of its expected outputs; a line whose
status value begins with 3, 4 or 9 is a critical status observed after the statement. Read by hand: lines that only look like a
status (a key, a record text, `FROM 45XY`, `S30`) are no hit (l1c38_write_alt_key_dup_order, l1c38_write_key_any_order,
1985-GR-XV_3_2_4-1, 1985-SR-XVI_3_3_2-p1/p2, 1985-GR-VII_4_5_4-4, g85_bf21_06, g85_bf18_08); a status read through a MOVE or an
IF (1985-GR-III_2-p108, p205) and the USE-A displays of g85_bf18_02/05/07/09 were added by hand. A test whose only critical status is
shown inside a USE procedure that ends the run unit itself (STOP RUN in the declaratives) leaves the implementor's action nothing
to decide and stays portable: 25 tests (1985-GR-IX_1_3_4-L2_4, -L2_5, g85_f19_01, g85_f19_03, g85_f19_04, g85_f19_05,
1985-GR-VII_1_3_5-3, -L2_3, -L2_4, 1985-GR-VII_4_7_4-10, 1985-GR-VIII_1_3_4-4, -5, -L2_4, -L2_5, -L2_6, 1985-GR-VIII_4_2_4-2,
1985-GR-VIII_4_4_4-1, 1985-GR-VIII_4_5_4-11, -12, 1985-GR-VIII_4_9_4-1, 1985-FMT-XIII_4_8_2, 1985-GR-XIII_4_8_4-2, -7,
g85_bf27_07, g85_bf28_04; 1985-GR-XIII_4_8_4-1 likewise). The sweep reads what the expected output shows, not an execution: a
test that continues past a critical status and never displays it is not found; kb/Work PB6883 found two such tests, and replaced this reading by an
execution of every test under the I-O status trace (addendum `PB6883/2026-12-07-execution-based-status-reading.md`).

**The 129 tests restored to `portable: unverified`:**

```
1985-FMT-VII_4_2_2 1985-GR-III_2-p100 1985-GR-III_2-p108 1985-GR-III_2-p136 1985-GR-III_2-p205 1985-GR-II_6_5_1-4 1985-GR-IX_4_2_4-2
1985-GR-IX_4_4_4-1 1985-GR-IX_4_4_4-19 1985-GR-IX_4_4_4-3 1985-GR-IX_4_4_4-5 1985-GR-IX_4_5_4-11 1985-GR-IX_4_5_4-12 1985-GR-IX_4_9_4-1
1985-GR-VIII_1_3_1-p1 1985-GR-VIII_2_6_1-p1 1985-GR-VIII_4_4_4-19 1985-GR-VIII_4_5_4-16 1985-GR-VII_1_3_5-p1 1985-GR-VII_2_12-p1 1985-GR-VII_3_6_1-p1
1985-GR-VII_3_8_4-10 1985-GR-VII_4_2_4-3 1985-GR-VII_4_3_4-26 1985-GR-VII_4_3_4-4 1985-GR-VII_4_4_4-12 1985-GR-VII_4_5_4-1 1985-GR-XIII_4_2_1-p1
1985-GR-XV_3_2_4-2 g85_bf18_02 g85_bf18_05 g85_bf18_07 g85_bf18_09 g85_bf19_01 g85_bf19_02 g85_bf19_03 g85_bf19_04 g85_bf23_01 g85_bf24_06
g85_bf24_07 g85_bf24_08 g85_bf25_02 g85_bf25_03 g85_bf25_05 g85_bf25_06 g85_bf26_01 g85_bf26_03 g85_bf26_04 g85_bf26_07 g85_bf26_08 g85_bf26_09
g85_bf29_02 g85_bf30_03 g85_bf30_04 g85_f15_01 g85_f15_02 g85_f15_03 g85_f16_01 g85_f16_02 g85_f16_03 g85_f18_02 g85_f18_03 g85_f20_01 g85_f20_02
g85_f20_03 g85_f20_04 g85_f20_05 g85_f20_07 g85_f20_08 g85_f25_01 g85_f25_04 l1_delete_invalid_key_transfer l1_open_not_open_statements
l1_open_status_updated l1c20_odo_record_varying_no_depending l1c23_record_varying_bounds_depending l1c26_rewrite_relative_invalid_key
open_fixed_attribute_conflict pb1168_rs_rewrite_size_gr16 pb1190_varying_advancing_bounds pb140_close_status pb141_close_forms
pb1515_io_status_07_keyed_organizations pb1515_io_status_07_open_close_only pb2700_sort_merge_missing_using_covered
pb3256_fd_record_size_redefiners_add_nothing_85 pb336_optional_absent_read_46 pb336_optional_absent_read_46_85 pb344_use_mode_read_exception_85
pb359_unsuccessful_read_start_position pb369_global_file_use_selection pb370_use_file_beats_mode pb5200_use_mode_not_stale_after_failed_open
pb5200_use_mode_of_failed_implicit_open_sort_merge pb5200_use_mode_of_open_refused_closed_with_lock_38 pb5200_use_mode_of_refused_open_41
pb5210_close_lock_exception_paths_85 pb5210_close_lock_locks_physical_file_85 pb526_linage_ec_condition_85
pb5292-write-from-debugging-section-then-use-procedure pb5768_release_in_declarative_nested_io_85 pb5768_release_in_declarative_open_mode_use_85
pb5768_release_in_declarative_performed_io_85 pb5768_release_in_declarative_reached_by_call_85 pb5810_record_depending_elementary_relative
pb5811_read_odo_past_maximum_by_edition pb5815_print_file_not_read_back_85 pb5815_print_file_open_use_declarative_85
pb5821_use_global_input_excepts_named_file pb5825_use_output_for_file_open_output pb5845_linage_open_refused_85
pb5847_cancel_implicit_close_status_85 pb5847_initial_exit_implicit_close_status_85 pb5878-report-file-both-modes-85
pb5878_use_both_modes_open_mode_runs pb5882_io_status_1985_values pb5915_line_delimited_rewrite_size_85 pb5924-io-critical-file-status-continues-85
pb5924-io-critical-use-continues-85 pb5924-rel-critical-after-use-85 pb5924-rel-critical-status-continues-85 pb5924-seq-critical-after-use-85
pb5924-seq-critical-status-continues-85 pb5924-seq-update-in-place-85 pb6752-seq-write-rewrite-status pb6755-merge-giving-failed-write-closes-85
pb6767-critical-using-open-terminates-85 pb6854-seq-indirectly-contained-85 pb810_read_46_takes_no_at_end
```

Their 126 entries in `baselines/gnucobol.json` went (a baseline names suite tests only); `measurements/gnucobol.json` keeps their
verdicts and causes (the population is every accepted test, suite or not). The pb1080 and pb4810 style tests of `_unassigned/` are
no suite tests and unchanged.

A portable witness of a critical status is still possible: a test whose USE procedure displays the status and ends the run unit
(the 25 above are that shape), one critical status per run.

## 2 and 3. The USAGE lint

`cobol_source.USAGE_FORMATS` is the one table: §1985:VI.5.14.2 (BINARY, COMPUTATIONAL, COMP, DISPLAY, INDEX, PACKED-DECIMAL), §2002:13.16.58
(adds BINARY-CHAR/-SHORT/-LONG/-DOUBLE, BIT, FLOAT-SHORT/-LONG/-EXTENDED, NATIONAL, OBJECT REFERENCE, POINTER, PROGRAM-POINTER),
§2014:13.18.60.1 (adds FLOAT-BINARY-32/64/128, FLOAT-DECIMAL-16/34, FUNCTION-POINTER), §2023:13.18.60.2 (adds MESSAGE-TAG); `_entry`
reads the usage words once (`_Entry.usage_words`) and `usage_issues(tokens, editions)` holds a test to the format of every edition it
is accepted at. The message now reads `<word> is no usage of the <year> USAGE format (<citation>), an edition this test is accepted at`:
the 1985 format, not SR3/SR4 (which name neither DISPLAY nor INDEX), and the oldest accepted edition that lacks the word (pb3538,
accepted from 2002, no longer reads "in 1985"). Self-tests (`case_usage_*`): each implementor word at each edition refused; each later
edition's added usage refused below the edition that names it and accepted from it (every one of the 19 words); 1985, 2002, 2014 and
2023 messages; name-slot and GROUP-USAGE words not usages. Sweep: `generate.py --check` GREEN with the lint on, so no accepted test of
`cases/` writes a usage below its edition's format; nothing restored.

## 4. The 13 tests with no GnuCOBOL verdict (`run.py --compiler gnucobol --editions 85`, WSL, cobc 3.2.0, `-std=cobol85`)

Measured 2026-12-07 (the five tests outside the suite with their header mark lifted for the run only):

| test | verdict | cause |
|---|---|---|
| pb6771-external-relative-key-other-name-85, pb6771-external-relative-key-redefines-85 | PASS | |
| pb6498-goto-alter-paragraph-of-duplicated-section-85, pb6498-perform-paragraph-of-duplicated-section-85 | FAIL: `redefinition of 'S1'` | gnucobol-nonconformance §1985:IV.4.3.8.1 ("Identical user-defined names may appear in a source program; however, uniqueness must then be established through qualification"; two sections S1 with `P2 OF S1`) |
| pb6752-seq/idx/rel-write-rewrite-status, pb6854-idx-key-in-non-global-record-85, -seq-indirectly-contained-85, -seq-larger-non-global-record-85, -seq-linage-footing-operands-85, -seq-varying-depending-on-85 | FAIL: cobc generates C that does not compile (`'h_SF' undeclared`, `'f_3' undeclared`, `label 'l_1' used but not defined`) for a WRITE or REWRITE in a contained program of a file the container declares | gnucobol-nonconformance §1985:X.4.6.4 GR2 ("A statement in a program contained directly or indirectly within a program which describes a global name may reference that name without describing it again"); `cite.py --check` OK |
| pb6767-critical-using-open-terminates-85 | FAIL: `L1-AFTER=` shows `\x00\x00` for '35' | gnucobol-nonconformance §1985:XI.4.4.4 GR9 (the USING file's initiation is "performed as if an OPEN statement with the INPUT phrase had been executed", so its I-O status is set); the test is also non-portable by section 1 |

`suite_status --edition 85`: before `rows 784 · second compiler 13`; after `rows 928 · points 1006 · NIST 6651 · second compiler 0 ·
transcription 0`; tests in the suites over all editions 2401 -> 2272. The rows term rises by 144: those rows' only cleared witnesses
pinned the implementor's action, and a row is witnessed again by a test of the USE-and-STOP-RUN shape above.
