## Entry 4754 — 2026-12-13 17:21 PST — The 1985 coverage measure credits every point a legal program can earn, and emits none it cannot

Five notes (PB7026, PB7092, PB7093, PB7094, PB7095) were one defect seen five ways: `coverage.py`'s catalog held points the matcher
could not credit, or the catalog's figure reading made a point no legal text could earn. The points term was 522 owed; it is 299.

**Frames.** `coverage.NO_FRAME` is gone and `frames_of` raises for a row it cannot place. The division rows, the section header and
SEARCH ALL are nodes of their grammar rules, read with their own operand set (`OWN_OPERANDS`, one more `points-batch` reading per
distinct set). COPY, REPLACE and the Identification Division's comment-entry paragraphs are read from the test's own text by
`harness/text_frames.py` (`SourceLine.entry` counts the entry lines the reference-format conversion drops); the nonnumeric literal is
its one lexer token spelled as the format prints it. `ParseNodeReader` keeps NEXT SENTENCE as its two words.

**Matcher.** One marking rule: an alternative written empty, and every optional inside an omitted bracket, is `omit`; an alternative the
text did not take credits nothing (`BLOCK CONTAINS 3 RECORDS` leaves CHARACTERS unchosen, not omitted).
ACCESS MODE's RELATIVE KEY phrase, which the grammar parses beside the format, is credited by matching each window of the SELECT entry
that starts at the format's first word. The tooling fix was chosen over a grammar change because the grammar parses one clause for
every edition: at 1985 the phrase is legal only right after ACCESS MODE (§1985:VIII.2.4.3 SR5, "the RELATIVE KEY phrase within the
ACCESS MODE clause"), and the key written alone or first is the 2002 clause (§2002:F.2 item 112), which the version check already
flags at 1985 and which the window, rightly, does not credit as the phrase.

**Catalog.** `1S` on page VI-122 is the standard's misprint of `IS` (`formats.PRINTED_MISPRINTS`); ACCESS MODE's `{RANDOM | DYNAMIC}`
was read as a sequence; report group format 3 had RESET outside the SUM row (page XIII-21 rendered, `DECIDED_READINGS`); the RECORD clause of the
Inter-Program Communication FD formats and the SD format had `[DEPENDING ON data-name-1]` as a fourth alternative of its brace, where
pages X-16 and XI-7 print it under the VARYING row (`formats._record_clause`). The catalog
grows from 3844 to 3846 points.

**One check.** `harness/reachable.py` builds from each format's tree a text on which each point's event happens and runs the matcher
on it; `coverage.py --check` fails on a point no text earns. It finds 0 of 3846 now and 80 under the old matcher.

**Crosswalk.** An unenumerated PAR-NAME site can be adjudicated (`basis`, `rows`); the build keeps it verbatim and the audit checks it.
NC107A:1808 and NC210A:664 and :726 are adjudicated; the NIST term goes from 1562 to 1559. The `rep:BY+BEFORE+AFTER` point of INSPECT
format 3 is no tooling defect: the matcher credits it on `ALL "A" BY "1" "B" BY "2"`, so it stays owed to the content slice.

**Measure.** `suite_status.py --edition 85`: points 522 to 299, NIST 1562 to 1559, rows 148 unchanged. Slices (points): PB7028 21, PB7029 73,
PB7030 8, PB7031 3, PB7032 0, PB7033 54, PB7034 7, PB7035 133; PB7026's slice (133 before) no longer exists. Re-recorded: `wiseowl/points/*.json`,
`wiseowl/points-inputs.json` (the matcher and mapping changed, so every record's reading digest moved), `scripts/spec/data/format-points-1985.json`.

**Tests.** `selftests/coverage` (cases 22 to 27 new, 11, 12 and 17 rewritten), `selftests/crosswalk` case_28, `selftests/cobol_source`
comment-entry counts, `selftests/suite_slices`: all green; `coverage.py --edition 85 --check` prints `POINTS 85: CURRENT`.

