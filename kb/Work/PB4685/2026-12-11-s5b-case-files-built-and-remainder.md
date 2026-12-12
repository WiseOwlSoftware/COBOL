# PB4685 addendum (2026-12-11): the case file is built and the tree migrated; what S5b still owes

Branch `worktree-agent-acd74a77613408916`. The note stays `open`: the migration landed but the pieces below are not built.

## Built (DEVLOG `pending-s5b-case-files.md`)

- `conformance-suite/harness/casefile.py` (reader, writer, driver, section splitter, `main`/alone rules, refusals), the
  case-file reader and checks in `generate.py`, the per-test artifacts (`programs/<id>.cob`, `expected/<id>.out`) and
  manifest fields `file`, `folder`, `driven` (paths beginning `~/` resolve against the generated directory), both runners
  judging a driven test on its section (`run.py`; `tests/_shared/DriverSections.cs`, `ConformanceSuiteRunner`).
- `group.py` and the one migration: 11,951 tests into 3,312 case files, 1,832 of them `main` (the 128 whose status read was
  `use-ends-run`, the tests `generate.py` refuses as unable to share a run, the end-of-run clauses, `build` and `servers`
  tests and `_unassigned/`). Test ids are unchanged; `conformance:` refs are `case-template` forms in the inventory schema.
- Readers moved to case files: `reformat.py` (whole free-form file), `place_witnesses.py` (a one-test case file),
  `status_reads.py`, `critical_status.py`, `lineage_reads.py`, `audit_annex_a1.py`, `inventory_schema.py`,
  `TestRepo.SuiteCase` (materializes a test's text), the path refs in docs, tests and scripts.

## Not built (the remainder, in the order the design needs it)

1. `generate.py --profile` and the grouped programs of the design (§4): a program per profile and file, so the suite runs
   the 3,312 files in one run unit each. Today every test still runs as its own program (`programs/<id>.cob`), driven
   tests with their own driver; the grouped run, the three-step run with INTERFERENCE (design §5) and "one xUnit result
   per test" of a grouped run are not built, in either runner.
2. The adapters' entry statement (the grouped program's own CALL form per compiler).
3. The per-file WiseOwl layer: `wiseowl/diagnostics/<id>.json` and `wiseowl/options/<id>.json` are still one file per test
   (design §6 step 2 moves them to a `.jsonl` per case file, keyed by test id); a diagnosis position is now counted from
   the test's first line.
4. `group.py` converts no free-form test to fixed form (`reformat.py` converts a whole free-form file, S8); free tests stay
   in their `-free-NN` files.
5. `rewrite.py` and `obligations.py --repair-headers` still read one test per file; `clear.py` works on a whole case file
   (it strips and restores the mark of every test of the file together).
6. Seven tests that display a source line number had their expected lines shifted to the test text's own lines
   (a `main` test is its own program; a driven test must not display a line number).
