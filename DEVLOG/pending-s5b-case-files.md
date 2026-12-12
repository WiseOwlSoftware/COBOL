## S5b: the conformance suite's tests move into case files (kb/Work PB4685)

The 11,951 tests of the two trees were one file each (a header, a program, `.out` files beside it). They are now 3,312
case files: a file block, then a test block before each test's program, grouped by clause folder and source format
(`group.py`, run once; test ids unchanged, so every `conformance:cases/<folder>/<id>` ref of the inventory stands, and
the inventory schema's conformance form is now a `case-template` that resolves by the `id` field of a test block).

**The mechanism.** `conformance-suite/harness/casefile.py` is the one reader and writer: blocks, a test's program text,
the driver `WODRIVER` (prints `*TEST <id>`, CALLs the test's first program that is no prototype, prints `*DONE`; a fixed-form
literal that would pass column 72 is continued), the section splitter (a shared fixture, `sections-fixture.json`, holds
Python's and `tests/_shared/DriverSections.cs` to the same answers), and what runs alone. `generate.py` reads case files,
refuses the case-file faults (a shared outermost unit name or external file name, a STOP statement or a missing END
marker in a test under the driver, a section with no test or an empty one, more than 25 tests), and writes
`programs/<id>/<id>.cob` and `expected/<id>.out` into the suites directory; a manifest path beginning `~/` resolves against that
directory and each entry carries `file`, `folder` and `driven`. `run.py` and the in-process runner judge a driven test
on its section only ("the driver printed no section", "the run ended inside the test").

**The migration.** 1,832 tests are `main` and run alone with their STOP RUN: the 128 whose status read at the base was
`use-ends-run` (a STOP RUN inside a USE procedure ends the run, and GOBACK would not), the tests the generator proves
cannot share a run (a compiler directive, REPLACE, LOCALE, RANDOM, an exception condition, a prototype, a `STOP RUN WITH`),
the end-of-run clauses, `build` and `servers` tests, `_unassigned/`, a test whose first program has no Procedure
Division. 13 tests that displayed nothing take `DISPLAY "OK"` as the first statement of their Procedure Division. Seven
tests that display a source line number had those numbers recounted from the test's own first line, as did the 60 diagnosis
positions that name one.

**Readers moved.** `reformat.py` converts a whole free-form case file; `place_witnesses.py` writes a one-test case file;
`status_reads.py`, `critical_status.py` and `coverage.py` digest a test's text; `lineage_reads.py`, `audit_annex_a1.py`
and `inventory_schema.py` resolve a ref by the test id; `TestRepo.SuiteCase` writes a test's text out of its case file;
`clear.py` works on a whole file. The path references of docs, tests and scripts to the old `.cob` files were rewritten.
Status reads and the 85 points record were re-recorded: the same verdict per test as before (85: none 962, use-ends-run
128 at the base, the 128 are now `main`), only the digests changed.

**Not built here**, in `kb/Work/PB4685/2026-12-11-s5b-case-files-built-and-remainder.md`: the grouped programs of
`generate.py --profile`, the three-step run with INTERFERENCE, the adapters' entry statement, the per-file diagnosis and
options files, the free-to-fixed step of `group.py`, and `rewrite.py`/`obligations.py` on case files.
