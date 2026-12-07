## PB6888 group B: portable witnesses for the 54 relative-file and report-file rows the critical-status sweeps withdrew

PB6880 and PB6883 withdrew every portable 85 test that goes on past a critical I-O status, because §1985:VII.1.3.5 p3 (and
VIII.1.3.4 p3, IX.1.3.4 p3) leave what follows to the implementor. 152 observable rows lost their only witness; this entry is
the 54 of chapters VIII (relative I-O) and XIII (report writer I-O). No compiler change was needed or made.

**What the re-probe showed.** The 54 rows lead to 30 withdrawn tests (`git log -S` and the headers' `rules` lists). Each program
reaches a critical status late (the last statement, or after the observations the row's rule fixes), so each yields a witness
by keeping the observations and making the one critical status the last thing the run does: a FILE STATUS item and a USE
procedure that displays the status and executes STOP RUN. The sweep's shape (one critical status per run) decided the
splits: `g85_bf18_05`, `g85_bf18_09`, `l1c26_rewrite_relative_invalid_key`, `pb370_use_file_beats_mode` and `g85_bf26_09` each
had several critical statuses and became two or three tests.

**An organization check found three wrong witnesses.** A VIII row is a relative-file rule and an XIII row a report-file rule;
`pb140_close_status`, `pb141_close_forms` and `pb1190_varying_advancing_bounds` are sequential programs whose headers listed every
organization's row. Their new siblings are not copies: `pb140_close_status-relative-use-85` is relative (and drops REEL/UNIT, which a relative
CLOSE does not have, COBOL1693), `pb6888-report-close-forms-85` is a report file (OPEN and CLOSE NO REWIND, REEL, UNIT, a plain CLOSE,
then the 42), and `pb6888-rel-write-size-large/small-85` are new relative WRITE tests (44 for 9 and for 2 characters in a 3-to-8 record).
`g85_bf29_02`'s DK widened to PIC 99 so the 14-status key-size leg is not part of the witness.

**Goldens.** 33 new tests in `conformance-suite/cases/<clause>@1985-<Name>/`, all accepted at 85 only, each beside the sibling it
adapts; expected outputs are the 1985 rules' (the notes' 39 citations all `cite.py --check` OK), not runs; WiseOwl passes all 32 that remain
and `status_reads.py --edition 85 --record` reads every one `use-ends-run` (28 kept before, 61 now). `coverage.py --edition 85 --record` gave
them their points records. `suite_status --edition 85`: rows 936 to 882 for this group alone (the 54), points, NIST and transcription unchanged. Review
round 1 reopened two of the 54 with no portable witness (VIII.4.5.4-16, the READ length conflict, whose OPEN may refuse the file first,
§1985:VIII.4.4.4 GR8; XIII.4.5.4-8, NO REWIND ignored where the medium makes it inapplicable) and withdrew `1985-GR-VIII_4_5_4-16-use-85`.

**Second compiler.** GnuCOBOL 3.2.0 at `-std=cobol85`: 26 PASS, 6 FAIL over the 32 tests that review round 1 left, each FAIL adjudicated `gnucobol-nonconformance`: the first five are
the causes of their withdrawn originals (REWRITE/DELETE of an absent record in dynamic access without an invalid key,
OPTIONAL applied to OUTPUT, DELETE moving the file position indicator, a REWRITE that keeps the old record length); one is new
(`pb6888-rel-write-size-large-85`: no 44 for a record above the maximum). The 39 of a record-size mismatch at OPEN and the 07 of an
OPEN WITH NO REWIND are implementor latitude (§1985:VIII.4.4.4 GR8; the medium), so their tests were withdrawn or now show the status class.

**Not done, with the reason.** `pb5878-report-file-both-modes-85` stays `portable: unverified`: its two USE procedures both apply to an
OPEN EXTEND of a file open OUTPUT and the standard orders neither (an implementor choice). Row-by-row mapping and the no-sibling
withdrawn tests are in `kb/Work/PB6888/2026-12-07-rows-b.md`.

**Verdicts.** `generate.py --check` GREEN (11674 tests); `generate.py --self-test` ALL GREEN; `dotnet test` over the new ids Passed 36,
Failed 0; `gate.py --audits-only` see the report.
