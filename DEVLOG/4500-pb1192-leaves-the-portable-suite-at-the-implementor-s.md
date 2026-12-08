## Entry 4500 — 2026-12-07 18:10 PST — pb1192 leaves the portable suite at the implementor's boundary, a stale baseline has its self-test, the eight 2002 GnuCOBOL failures have causes, `measurements.py record` selects its population (PB6903)

PB6903 (leads from the review of PR #2522). Four mechanisms of one root: what the portable suites hold and what the second
compiler's records say about it.

**pb1192 and the boundary sweep.** `pb1192_relative_write_boundary_85` expected `24` for record number 3 000 000 000 and `00` for
600 000 000, both an implementor's boundary ("The implementor specifies the manner in which these boundaries are defined",
§1985:VIII.1.3.4; §2002:9.1.12.4 GR4; PB6900 had cited §2002:14.8.47.3 GR29b for the 2002 form, which is not where the 2002 text
says it). The test is split: the portable half (moved to `14.9.51-WRITE`, rules GR-14.9.51.4-29 and -33) keeps the in-bounds key and
the sequential one-digit-key legs, the new `pb1192_relative_write_implementor_boundary_85` (`portable: unverified`) keeps the two
boundary legs and the DOC-A.1-107 / GR-9.1.13.5-4 witness role; six inventory rows and the DOC-A.1-107 page follow. One query over
every held edition's suite manifests (a script in the addendum) found it the only boundary of 2 284 tests; before the split it printed
14 hits, after it 12, none a boundary. `suite_status --edition 85`: 791 before and after. GnuCOBOL 3.2.0 answers `SEQ10=00 VALID`
on the portable half, a departure from §1985:VIII.1.3.4 and §2002:14.8.47.3 GR25a (a lead, not a golden change).

**The stale-baseline self-test.** `generate.py --self-test` plants a baseline naming a test no suite holds (with the profile and
adapter its tree check needs) and requires RED, no refusal and the suites written. Deleting the `config.stale_records` loop in
`generate()` on the real file fails that arm; restored, ALL GREEN.

**The eight 2002 failures.** All `gnucobol-nonconformance` against the 2002 text (a floating-point numeric-edited item's `E` counted in
its size, §2002:13.16.38.3 GR13; an arithmetic-expression SUM addend, §2002:13.16.52.2 SR1; the OPTIONS ARITHMETIC IS STANDARD
clause, §2002:11.8.4.2 GR2, four tests; USE AFTER EXCEPTION CONDITION, §2002:14.8.45 Format 3, two tests). The root: a
`gnucobol-nonconformance` could cite only the 85 text (`§1985:` or `§1989:`), so a 2002 failure had no citation to give;
`measurements.CITATIONS` is now per edition and refuses another edition's text.

**`measurements.py record` selects its population.** `select()` takes the edition's population out of a whole run's `results.json`
and counts the rest (85: 354, 2002: 258) instead of refusing the file; PB6900's scratch filter is gone. Recorded: 85 2086 of 2086
(no change), 2002 11 of 646, from the one whole run that also recorded the baseline (`CHANGES: none`).

Self-review: architecture (one `select`, one `CITATIONS` table, the population still read by `measurements.populations` for both
`record` and `suite_status`), code (each citation `cite.py --check`ed; the 2002 sentence of the boundary now cited at its own
clause), duplication (the sweep is one script in the addendum, the portable half and the implementor half share no code), sibling
sweep (every other boundary-sized literal listed in the addendum). Targeted tests: `generate.py --self-test` ALL GREEN, the
measurements self-test GREEN (mutation RED), `dotnet test --filter DisplayName~pb1192` 4 of 4 Passed (`Conformance.trx`).
Re-recorded files (intended): `wiseowl/status-reads/85.json`, `2002.json`, `wiseowl/points-inputs.json`, `wiseowl/points/pb1192_*.json`,
`measurements/gnucobol.json`.

