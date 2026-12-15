## Entry 4770 — 2026-12-14 16:03 PST — A points record's freshness key now holds every module the measure is built from, so a matcher change stales the records

kb/Work PB7148. Account 2, for the 1985 suite, at mythos's request.

A points record names what it was measured from: the test's text, the catalog and the reading. The reading held seven
hand-picked functions and a few tables. So when the PB7026 matcher change merged into the PB7024 residue branch,
`coverage.py --check` still read CURRENT, and 36 records of the old reading landed on main.

`reading_of` now holds the source of every module the measure is built from. `coverage.measure_sources` reads that set from
the module-level import statements within the harness, so a harness helper added later is keyed once it is imported.
The set is exactly `coverage.py`, `formats.py`, `points.py`, `text_frames.py` and `cobol_text.py`. The transcription
readers in `scripts/spec` that build the catalog are keyed through the catalog's digest, and the console helper decides
nothing. A harness module that `scripts/spec` shadows on the import path is refused. Imports inside a function choose which
tests are measured, or audit the record, and are left out.

To keep the lint out of the key, the text layer of `cobol_source.py` moves into a new module, `cobol_text.py`: the
reference format, the tokens, the COPY and REPLACE text and `skip_parens`. `cobol_source.py` keeps the source units, the data
descriptions and the portability lint, which decide no credit. Before the split the text layer was 500 of its 3,400 lines.
Every caller names `cobol_text` directly.

The parse itself stays out of the key, as PB6565 decided. The nightly `--verify` re-parse catches a compiler change.

The 2875 records were re-measured under the new key. Each one's reading moved, and no record's points, text or catalog
changed, so the split changes no credit. A new coverage self-test case replays the defect.

