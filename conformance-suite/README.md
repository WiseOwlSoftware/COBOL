# The per-edition COBOL conformance suites

One tree of compiler-neutral tests, filed by ISO/IEC 1989:2023 clause, from which four suites are generated, one per
edition of standard COBOL (85, 2002, 2014, 2023). The design is
[`docs/rearchitecture/DESIGN-conformance-suite.md`](../docs/rearchitecture/DESIGN-conformance-suite.md) (kb/Work
PB3160, PB4614); this folder is built slice by slice from its §13.

## The tree

| Path | What it holds |
|---|---|
| `cases/<clause>/` | The tests, filed by ISO clause (`14.9.8-COMPUTE/`), each `<id>.cob` with its expected outputs and the files it declares. `cases/_unassigned/` holds tests no rule cites yet; the suites leave them out |
| `wiseowl/cases/<clause>/` | WiseOwl COBOL's own regression tests, in the same format, never part of a suite |
| `wiseowl/diagnostics/<id>.json` | WiseOwl COBOL's refusals, one file per refused test: the editions at which it refuses the program and the code or text it reports |
| `wiseowl/options/<id>.json` | The WiseOwl compile options of a WiseOwl test, one file per test (`<id>.<step file>.json` for one build step or one `servers` file of a multi-unit test) |
| `implementor-defined.json` | The Annex A.1 items whose values the standard enumerates, and those values |
| `harness/generate.py` | The one reader of the test headers: refuses a malformed test (and a malformed adapter, profile or baseline), writes the suites, reports completeness |
| `harness/requires.py` | The optional and processor-dependent elements a program text uses and the form of a report file it assumes, at which editions each applies and by which item of the edition's text (`ANNEX`), and those a header omits (`[--edition E] [--apply]`); and the checking for exception conditions a test enables. `generate.py` refuses a test of `cases/` that does not name them (design §3.1) |
| `harness/conditions-not-detected.json` | The tests that enable that checking and whose expected result needs no condition to be detected, by reason (design §3.1) |
| `harness/run.py` | The harness: runs the suites against a compiler through its adapter and reports a verdict per test |
| `harness/reformat.py` | Converts a free-form test (and the library text it copies) to fixed form in place, in the 1985 layout, refusing what it cannot convert with certainty: a test that must witness a row before 2002 is fixed form (kb/Work PB5754; design §3.6) |
| `harness/obligations.py` | The 1985 (and each held edition's) catalog rows by what witnesses them: a cleared test, an uncleared accepted test, a refusal only, or none; `--repair-headers` names an omitted row in its test's header |
| `harness/measurements.py` | Records a second compiler's verdicts over the tests an edition's catalog rows name, with each failure's bucket, its cause and the upstream records it shows, and counts what is still unrecorded, unclassified or unlinked (`owed`; `judge` writes causes and links); a run of some tests re-measures only those and keeps the rest |
| `harness/measure_version.py` | Measures another version of a second compiler (`--version "3.3-dev r5751" --install DIR`) beside the recorded one, whole or in parts that resume (`--edition`, `--tests N`) |
| `harness/crosswalk.py` | The NIST-85 crosswalk: each CCVS85 unit (a paragraph-name test or an expected flag) and its mechanical map to the 1985 catalog's rows through NIST's own ANSI references, written to `tests/nist/crosswalk/<program>.json` (`--build` keeps every adjudicated entry verbatim and reports one the program no longer supports); `--check` audits the files, and `unmet(85)` is the status line's NIST term |
| `harness/suite_status.py` | One edition's status line: the rows, points, NIST, second-compiler and transcription terms, `COMPLETE` only when all are zero |
| `harness/process_memory.py` | What a process of a test and its children hold in memory, for the limit that ends a runaway |
| `harness/config.py` | The formats of the adapters, profiles and baselines, and their one loader; the one rule, reader and writer of a record of one file per test |
| `harness/normalization-fixture.json` | The cases of the output normalization (each input and the text both runners make of it) and of the comparison (what both runners answer, exactly and by result lines) |
| `harness/implementor_names.py` | The placeholders a portable test writes for the names an implementor supplies (`SUITE-COMPUTER`, `SUITE-SWITCH`, `SUITE-SWITCH-2`, `SUITE-FEATURE`, `SUITE-DISPLAY-DEVICE`, `SUITE-ACCEPT-DEVICE`, `SUITE-LOCALE`, `SUITE-LOCALE-2`, `SUITE-OTHER-LC-TIME`, `SUITE-OTHER-LC-COLLATE`, `SUITE-OTHER-LC-CTYPE`, `SUITE-OTHER-LC-MONETARY`, `SUITE-OTHER-LC-MONETARY-SIGN`, `SUITE-OTHER-LC-MONETARY-GROUP`, `SUITE-LOCALE-CURRENCY`, `SUITE-WIDER-LC-CTYPE`, `SUITE-DISTINCT-LC-NUMERIC`, `SUITE-LOCALE-NAME`, `SUITE-LOCALE-MISSING`, `SUITE-LOCALE-INCOMPLETE`, `SUITE-ORDER-TABLE`, `SUITE-ORDER-TABLE-MISSING`, `SUITE-OTHER-ORDER-TABLE`, `SUITE-RECORD-DELIMITER`, `SUITE-ENTRY-CONVENTION`, `SUITE-SEND-FEATURE`, `SUITE-LONGER-LC-TIME`, `SUITE-PARTIAL-LC-COLLATE`, `SUITE-LOCALE-NATIONAL`, `SUITE-ORDER-TABLE-NATIONAL`, `SUITE-CODE-NAME`, `SUITE-LABEL-ITEM`, `SUITE-LABEL-ITEM-2`), what an adapter promises of each, and their substitution (design §3.3) |
| `harness/implementor-names-fixture.json` | The placeholders' cases: each source and what the substitution makes of it with an adapter's names |
| `harness/implementor-names-baseline.json` | The tests in a suite that still write a LOCALE or ORDER TABLE operand out; the list only shrinks |
| `adapters/<compiler>.json` | How the harness drives a compiler: its compile, run and flag-mode commands, its edition map, the options and environment variables that turn on what an edition requires, the implementor's names it supplies (written over a test's placeholders), how a diagnostic's line is read, which exit statuses indicate a normal and an error termination, file-name limits, crash codes |
| `profiles/<compiler>.json` | What a compiler claims: its editions, the Annex A.4 modules and A.3 elements it supports (with the evidence; `versions` adds what another version of it provides), its Annex A.1 values, the words it reserves beyond the standard |
| `baselines/<compiler>/<edition>/<test id>.json` | A compiler's recorded verdict of one test, against which a run reports its changes |
| `measurements/<compiler>/<edition>/<test id>.json` | A compiler's verdict of one test an edition's catalog rows name (cleared or not), a failure with its bucket, cause and upstream records (`defects`), and its verdict on each other version measured; `measurements/<compiler>/record.json` holds the compiler's version line, the editions whose record is complete, and per version the editions whose first measurement is complete and per edition the most failures with no cause or no link |
| `measurements/wiseowl/<edition>/<test id>.json` | A test WiseOwl FAILs or has NO VERDICT on (a passing test has no file), with its bucket (`refused-legal:`, `output-differs:`, `accepted-must-reject:`, `abend:`, `hang:`) and cause (`unclassified`, `test-defect`, `wiseowl-defect` with its kb/Work `note`); written by `measurements.py record --compiler wiseowl --edition 85 results.json`, checked against a run by `measurements.py verify` (kb/Work PB7195) |
| `wiseowl/status-reads/<edition>/<test id>.json` | Whether a portable test that declares a file goes on past a critical I-O status (design §3.3), as WiseOwl's run of it read it |
| `readings/<rule-digest>.json` | What readers found the cleared tests to show of one rule text: the rule's parts, and per test the parts it shows, with a digest of the test as it was read (design §6.1.1) |
| `harness/readings.py`, `harness/reading_digests.py` | The readings: `record FILE...` takes them as JSON lines, `prune` deletes those whose test or rule text has changed; and the two digests they stand on |
| `harness/strength.py` | Of the rows a cleared test witnesses, how many a test is read to show: strong, not shown and unread per edition and kind (`[--edition E] [--list STATE [--kind K]]`) |
| `suites/` | Build output, never committed: `suites/<edition>/manifest.json`, `suites/wiseowl/manifest.json`, `completeness.json` |
| `results/` | Build output, never committed: `results/<compiler>/results.json` and `junit.xml` |

## A test

A test is one COBOL program whose metadata block opens the file (design §3); only a SOURCE FORMAT directive may be the
line before it, in a test of that directive:

```cobol
      *>--- conformance-case
      *> id: compute-multi-receiver-size-error
      *> rules: [GR-14.9.8.4-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
```

`accept` is the editions at which the test compiles and runs with its expected output: `{from: <edition>}` is that edition
and every later one, so an edition added later inherits the test, and a list (`[2002, 2023]`) is any other set. The
generator refuses a list that is a run through the newest edition: it is written `{from: <edition>}` (design §3.5). A
flagged test's `at` and a WiseOwl diagnosis's `refuse-at` and `warn-at` take the same two forms.

Its expected stdout is `<id>.out`, `<id>.<edition>.out` where the standard's behaviour differs by edition, and
`<id>.<item>=<value>.out` for each value of an Annex A.1 item it names in `implementor-defined`. A test the standard
requires a compiler to diagnose carries `flag: {kind, at}`, names its `control` (the same program without the
violation) and marks the diagnosed line: `<<` opening the sequence number area in fixed form, a closing `*> <<` in free
form, by the form in effect at that line (`>>SOURCE FORMAT` switches it). Where the marked entry or statement holds an element that is archaic or obsolete at an edition of the flag, the control marks the
same place, and only a diagnostic of a severity or code that it does not draw there is the flag; `generate.py --check` names in a NOTE the
tests that lack this. A violation that is a disagreement of two entries marks a line of each and says in the flag's `conflict` which they
are: a diagnostic at either is the flag. A violation that is a construct never closed (a pseudo-text, a literal, a source unit without its end) marks the
line where it opens and says in the flag's `unclosed` what is never closed: a diagnostic there or at a later line is the flag, unless the control, which marks the same place, draws it too.
A violation inside a library text is marked in that text, and a diagnostic at the marked line or at the COPY statement is the flag. In free form a
comment line that is only the mark marks the next line, for a line that can hold no comment. A test of what a FLAG directive flags (kind `directive`) is accepted and flagged at the same editions, and its control, the
program without the directive, with OFF, or without the flagged text, marks the same place, where nothing is flagged. A test of an obsolete or
archaic element (kinds `obsolete` and `archaic`) is accepted and flagged too: its marked line holds that one element, and its control has it replaced
or taken away and marks the place. A test of the
external repository lists its `compilations`, each with the update and the flagging of differences asked for or declined; kind
`repository` is such a test that must be flagged. Every field, every expectation and the portability lint (what a portable test may DISPLAY) are in design §3.
A test shows no table element that stood above the DEPENDING ON item, also after that item has grown again: its content is undefined
(§2023:13.18.38.4 GR7) until a statement stores it. The lint sees this only where one paragraph shows it.

## Adding a test (the authoring guide)

The tests are the per-edition conformance evidence, WiseOwl COBOL's regression net, and the `test-ref` witnesses the traceability inventory cites as `conformance:<tree>/<clause folder>/<id>`
(`tests/version-matrix/inventory-schema.json`); `docs/CONFORMANCE.md` holds the implementor-defined determinations
the tests pin.

- **Where.** A test of a rule a program can observe portably goes in `cases/<clause>-<Name>/`, the folder of its
  rules' clause (`cases/14.9.8-COMPUTE/`). A test of a rule of an older held edition (a 1985 rule, named by its own
  catalog id, `1985-GR-VI.6.18.4-3`) exists at that edition alone and goes in the folder of its own clause, qualified by
  the year (`cases/VI.6.18@1985-INSPECT-STATEMENT/`; design §3.5). A test of WiseOwl COBOL's own behaviour goes in
  `wiseowl/cases/<clause>-<Name>/`: documented non-support, an implementor-defined value the standard does not
  enumerate, a WiseOwl compile option, free form at 85 (WiseOwl's `--source-format free` extension), a library
  folder `files` names directly (`<library>/<file>`). A test of `COPY X OF LIB` is portable: it declares the library
  and its texts in `libraries: {LIB: [X.cpy]}`, and each adapter maps the library to a folder of that name. The
  generator refuses a file under the removed `tests/conformance/`.
- **The program.** `<id>.cob`, opening with its metadata block (above; a long list continues on lines indented four
  spaces past `*>`, so a fixed-form block stays inside margin R and a free-form line inside its 255 positions), then a
  comment block naming the ISO clause, quoting the rule (each citation through `scripts/spec/cite.py --check`) and
  stating **why each leg can fail**. The expected values are DERIVED from the standard (or from a documented
  implementor determination), never copied from a run. `PROGRAM-ID`s are unique across both trees (.NET would serve a
  stale same-named assembly). UTF-8, no BOM, LF (`.gitattributes`); a library text may carry a UTF-16 or UTF-32 mark.
- **The expectation.** An accepted test's `<id>.out` is its exact standard output, compared through
  `CutRunner.Normalize` / `run.py`'s `normalize()` (LF, per-line trailing-space trim, no trailing newline); the `.out` of a
  test that shows or accepts a screen holds its result lines, each found in order among the terminal's controls, and the
  program writes each as ONE operand directly after `DISPLAY RESULT-GAP` (DESIGN-conformance-suite.md §3.3); a test that
  only proves translation ends in `STOP RUN` with an empty `.out`.
- **A standard input and an output file.** A test is run with its standard input closed (end of input) and judged on its
  standard output alone, so a rule that needs data from the input device, or whose effect shows only after the run unit
  has ended (STOP RUN's implicit CLOSE), declares what it needs in its header. `stdin: <file>` names a file beside the
  test (LF line ends only) that the program's run is fed; for an ACCEPT screen it holds the keys of the operator, a line end
  being the enter key; keys that one ACCEPT leaves go to the next, an adapter may feed the keys through a pseudo-terminal, and
  the expected output holds whether a key replaces the character at the cursor or is inserted before it, so the keys go to
  positions that hold spaces, or to an item whose content is the same either way (DESIGN-conformance-suite.md §3.1). The generator refuses a test that names a rule of the transfer
  of data from the input device (an ACCEPT statement's general rule about its device), executes an ACCEPT reading
  standard input and declares no `stdin`, since it would pin the end-of-input determination (kb/Work PB5755).
  `output-file: {name: <file the program writes in its run directory>, expected: <file beside the test holding its
  content>}` is compared with the same normalization as the standard output once the process has ended, in addition to
  the standard output; a missing file, a differing file and an absent expected file are three distinct FAILs that name
  the file (kb/Work PB5765). Both name files of the test's own folder (a bare name, never a path, never a `.out`), each
  file plays one part (`files`, `stdin`, `expected`), except that the output file may be one of `files`, a file that is there
  before the run, and only an accepted test declares them.
- **How the run unit ends.** `termination: error` says the operating system is told of an error termination (STOP RUN WITH ERROR) or an
  abnormal one (a fatal exception condition no procedure handles), `termination: normal` that it is told of a normal one (design
  §3.2). The test names `A.3-44` in `requires`, writes no exit status and no STATUS phrase, and prints a line before the end, so the
  output shows where the run unit ended. The runner reads the exit status by the adapter's `termination`,
  `{"normal": [0], "error": [1]}`, which comes from the compiler's documentation or source. A test that declares nothing is not judged on it.
- **An environment variable a WiseOwl test sets.** A test of `wiseowl/` whose program reads a runtime variable (the message
  control system's `WISEOWL_COBOL_MCS_SCHEDULED`, which names the terminal the MCS scheduled the program for) declares it as
  `environment: {WISEOWL_COBOL_MCS_SCHEDULED: T1}`. Each name begins `WISEOWL_COBOL_`, its value is not empty, and the variables the
  runner sets for every program (the MCS directory, the two default locales) are refused. The variables are set in the program's
  process before its run, and in that test's alone. A test of `cases/` declares none: which variable configures a run unit is the
  implementor's (design §3.1).
- **A program WiseOwl must refuse** names no `accept` edition and has a file `wiseowl/diagnostics/<id>.json`,
  `{"refuse-at": [<editions>], "expect": "<code or message substring>"}`: the editions WiseOwl refuses it at and what it reports.
  A flagged test that WiseOwl fails to report at every edition of its flag has its recorded failure (`measurements/wiseowl/`) in place of the file.
  A refusal is a file of its own, so two landings that each add one never edit the same file (kb/Work PB4147).
  `ConformanceSuiteTestsBase.WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic` compiles it at each and requires the
  front end or the binder to refuse it with that text. A clause pass (design §6 step 2) turns such a test into a
  flagged test with a control.
- **A program WiseOwl compiles and warns of** has the same file with `warn-at` in place of `refuse-at`, or beside it:
  `{"warn-at": [<editions>], "expect": "<code or message substring>"}`. Each edition is one the test is accepted or flagged at, and
  none is also in `refuse-at`. The generator carries it as `warns` on the test's own entry of the wiseowl manifest, and
  `SuiteTest_IsNoWorseThanItsVerdictAllows` requires the compile to succeed and to report that text as a warning, beside the
  test's own verdict (an accepted test's output, a flagged test's diagnostic at its marked line). A flagged test whose only
  WiseOwl behaviour is a warning needs this file and no refusal (kb/Work PB5461).
- **A WiseOwl compile option** a WiseOwl test needs is its file `wiseowl/options/<id>.json`, `{"<option>": "<value>"}` (`sign-encoding`:
  `ibm` · `ascii`; `numeric-display`: `decimal` · `digits`; `flag-extensions`: `on` · `off`; `repository-update`: `on` · `off`; `repository-definitions`: `on` · `off`; `conformance-checking`: `on` · `off`; `listing`: `on` · `off`, the text listing written beside the program's assembly as `<id>.lst` in its run directory, where the program may read it, kb/Work PB5926); the generator refuses one for a test of `cases/`. A build step (`wiseowl/options/<id>.<step file>.json`) may also name `std`, an edition (`85` · `2002` · `2014` · `2023`): the edition that unit compiles at, where the test's source and every other unit compile at the edition the test runs at (a program of an older edition called through a newer one's prototype); a whole test never names it.
- **An optional or processor-dependent element.** A program that uses one, also incidentally, states it in `requires` (design
  §3.1): `requires: [A.4.12]` for RESUME. The generator refuses a test that does not, and names the element;
  `python conformance-suite/harness/requires.py --apply` writes the names into the headers.
- **A report file read back.** How the print lines stand in the file is the implementor's, so a test that opens a report file under a
  second file description entry, or names it in `output-file`, states `A.1-159` in `requires`: the lines are text, each ended by a line
  end. The generator refuses a test that does not. A test whose expected result depends on a form feed at the end of a page states
  `A.1-159-page` too, which no check finds (design §3.1). Where LINE-COUNTER, PAGE-COUNTER or a USE BEFORE REPORTING procedure
  shows the rule, use that and read no file.
- **A printed file read back.** What an advance leaves in a file is the implementor's too, so a test that reads a file with a LINAGE
  clause, or one written with the ADVANCING phrase, under a second file description entry, or names it in `output-file`, states
  `A.3-37-line` in `requires`: an advance of n lines is n line ends in the file (LF or CR LF), and CLOSE ends the last line if it is
  not ended and writes nothing for the rest of the page. With ADVANCING PAGE and no LINAGE clause it states
  `A.3-37-page` too: a page advance is one form feed, directly before the record (AFTER) or after it (BEFORE), and there is no other.
  LF, FF and CR are ordinals 11, 13 and 14 of the native alphanumeric coded character set, as in ASCII. The generator refuses a test that does not, and `requires.py --apply` writes the
  names (design §3.1). Where LINAGE-COUNTER or the END-OF-PAGE phrase shows the rule, use that and read no file.
- **A second compiler's verdict.** A test that accepts at a held edition and names a row of that
  edition's catalog is in the second compiler's population (`harness/measurements.py`); at an edition of
  `measurements.WHOLE_POPULATION` (2002, 2023) the population is every test accepted or flagged there, a catalog row or not, so a 1985
  test placed at 2002 is measured there too. GnuCOBOL has no 2023 dialect: its adapter runs 2023 at `-std=cobol2014`. Once an edition's record is
  `complete` the generator counts every test of the population with no recorded verdict as owed; the tree stays GREEN and the test lands without it.
  To record one, on the host that has `cobc` (on Windows, under WSL): `generate.py --check --owed` names each unrecorded
  test; put them in a manifest that `run.py --suites` reads (a test of
  `portable: unverified` is in no suite, so take its entry from `suites/wiseowl/manifest.json`), run `run.py --compiler gnucobol --editions 85 --suites DIR`,
  and `measurements.py record --compiler gnucobol --edition 85 --version "cobc (GnuCOBOL) 3.2.0" results.json`. A FAIL or
  NO VERDICT then takes its cause (an UNLOCATED, a diagnostic away from the marked line, is recorded with the compiler's lines
  and takes none; design §5), each from its own diff read against the rule the test names, and one that is
  the compiler's names the `kb/Work` upstream notes it shows: `measurements.py judge --compiler gnucobol --from FILE.json`, a list
  of `{"edition", "test", "cause", "citation", "defects": ["PB<number>"]}`. A new failure without both is refused, because the
  counts of `measurements/gnucobol/record.json` only fall. A facility of an edition the compiler does not claim is
  `gnucobol-edition-unclaimed`, a request counted apart from the nonconformances.
  `python conformance-suite/harness/bring_current.py --scratch DIR` does these steps, and re-reads the status readings
  (design §3.3) at each edition a changed case runs at, in one run on a built tree, ending with `generate.py --check`'s
  verdict; `lineage_reads.py widen --apply` ends with it (kb/Work PB7511).
- **Migrated tests.** The programs of the former `tests/conformance/` corpus (design §6 step 1, kb/Work PB3177)
  carry `portable: unverified`, are accepted at the edition their old directory named, and wait for their clause
  pass; one no inventory row cited is in `cases/_unassigned/`.

## Running the generator

```
python conformance-suite/harness/generate.py            # refuse, or write suites/ and print the completeness report
python conformance-suite/harness/generate.py --out DIR  # the manifests only, written to DIR instead of suites/ (DIR new, empty or a previous run's output); --report adds the completeness report
python conformance-suite/harness/generate.py --check    # the refusals only, writing nothing
python conformance-suite/harness/generate.py --self-test
```

```
python conformance-suite/harness/suite_status.py --edition 85    # how far the 85 suite is from complete, term by term
python conformance-suite/harness/obligations.py [--edition 2002] # one edition's catalog rows by witness kind (default 85)
python conformance-suite/harness/strength.py [--edition 2002]    # of the witnessed rows, how many a test is read to show
python conformance-suite/harness/readings.py record FILE...      # record readings (JSON lines), all or none
python conformance-suite/harness/crosswalk.py --check            # the NIST-85 crosswalk files against the programs and the catalog
python conformance-suite/harness/measurements.py record --compiler gnucobol --edition 85 --version "<cobc --version line>" results.json
```

`--check` refuses a malformed test, adapter, profile or baseline in seconds, writing nothing.

## Running a suite against a compiler

Generate the suites first, then run them with the compiler's adapter (Python 3, standard library only):

```
python conformance-suite/harness/generate.py
python conformance-suite/harness/run.py --compiler wiseowl --set cobol=<path to the cobol command>
python3 conformance-suite/harness/run.py --compiler gnucobol            # where cobc is (on Windows, under WSL)
python conformance-suite/harness/run.py --compiler gnucobol --record-baseline
python conformance-suite/harness/run.py --self-test
```

`--editions 85,2014` and `--test <id>` narrow a run, `--jobs`, `--hang-guard` and `--keep` tune it. Each test runs in
its own fresh working directory with its declared files and stdin closed (or fed the file its `stdin` declares). Its verdict is **PASS**, **FAIL** (the
output differs, an accepted test did not translate or run, or no diagnostic was reported at a flagged test's marked
line), **UNLOCATED** (the compiler diagnosed the program only away from the marked line: no pass, its lines kept in the
results), **NOT APPLICABLE** (the profile lacks the edition, a required module or element, the test writes a placeholder the
adapter gives no name, or it uses a word the compiler reserves beyond the standard; or a flagged test's control did not compile) or **NO VERDICT** (the compiler
crashed, whether by its exit status or by its own report of the fault; a process exceeded the hang guard or a size limit, its memory among them; or the harness could not run the
test). Results go to
`results/<compiler>/` as JSON and JUnit XML, with totals per edition and per clause and the changes against
`baselines/<compiler>/`: a run is RED only when a verdict became worse than the recorded one (or, with no
baseline, on any FAIL, UNLOCATED or NO VERDICT). `--record-baseline` with `--editions` re-records only those editions and keeps
the others' verdicts; it cannot be combined with `--test`.

### In WiseOwl COBOL's own test assembly

WiseOwl COBOL's test assembly `tests/WiseOwl.Cobol.Tests.Conformance` runs the suite in-process (design §5, §13 S1c):
`ConformanceSuiteTests` generates the manifests into a directory of its own (`generate.py --out`) and runs every test
of `suites/wiseowl/manifest.json` (both trees, at every edition each names) through `ConformanceSuiteRunner`, which
judges exactly as `run.py` does with the WiseOwl adapter, red on FAIL or NO VERDICT; and it compiles every refusal of
`wiseowl/diagnostics/` at its editions, expecting the refusal's code or text. `BothRunnersRealCommandDriftTests`
runs `run.py` with the real `cobol` command and program runs on a sample that walks every stratum (edition by kind) in
windows picked by the commit's first-parent count, so every test runs that way within 64 consecutive commits.

### Writing an adapter for another compiler

An adapter is configuration (`harness/config.py` documents every field). Its command templates fill `{source}`,
`{program}`, `{work}`, `{std}`, `{source-format}`, `{python}` and the adapter's own `variables`; `{edition-options}` stands
for the arguments `edition-options` lists for the test's edition, and `{repository-options}` for those of `repository`, which says how
the compiler updates the external repository and flags differences from it; leave `repository` out where the compiler has neither
mechanism, and the tests of several compilations are NOT APPLICABLE. Its `implementor-names` give
the compiler's own computer-name, switch-name, device-name, locales and so on for the placeholders of
`harness/implementor_names.py`; leave out one the compiler has no name for, and the tests that write it are NOT
APPLICABLE. `crash-exit-codes` and `crash-report` (a line of the compile's output) say how the compiler shows that it crashed, and
`compiler-remark` matches the diagnostics in which it speaks of itself, such as a facility it has not implemented: they flag
nothing. An adapter turns on what an edition requires and its compiler leaves off, never what relaxes a check. Its `flag` command invokes
the warning mechanism for violations; at 85 that is the one for nonstandard extensions, which is what flags a violation there. Its `elements`
command invokes the one that indicates the use of obsolete and archaic elements (design §3.2). The
shapes for two
compilers this repository cannot run, unverified:

- **IBM Enterprise COBOL** (z/OS, Python for z/OS): the warning mechanism is the `FLAGSTD` compiler option, the
  editions map to `FLAGSTD` levels, and an ASSIGN name is a DD name, so the adapter's `assign` sets an environment
  variable per declared file, or a `hook` (a `.py` file beside the adapter defining `compile(ctx)`, `run(ctx)`,
  `flag(ctx)` and `elements(ctx)`, each returning a `config.Step`) submits the compile and go steps as a batch job and reads the listing.
- **Rocket (Micro Focus) Visual COBOL**: `cob -x {source} -o {program}` with the standard-flagging directive (`FLAG`
  set to the edition's level) for the flag-mode; an ASSIGN name maps through `dd_<name>` environment variables.

## Acknowledgment

The tests quote ISO/IEC 1989:2023, whose Introduction permits reproducing the COBOL standard "in whole or in part"
and requests that the following acknowledgment paragraphs be reproduced in their entirety:

COBOL is an industry language and is not the property of any company or group of companies, or of any organization or
group of organizations.

No warranty, expressed or implied, is made by any contributor or by the CODASYL COBOL Committee as to the accuracy and
functioning of the programming system and language. Moreover, no responsibility is assumed by any contributor, or by
the committee, in connection therewith.

The authors and copyright holders of the copyrighted materials used herein:

— FLOW-MATIC™<sup>1</sup>;

— IBM®<sup>2</sup> Commercial Translator Form No F 28-8013, copyrighted 1959 by IBM;

— FACT©, DSI 27A5260-2760, copyrighted 1960 by Minneapolis-Honeywell

have specifically authorized the use of this material in whole or in part, in the COBOL specifications. Such
authorization extends to the reproduction and use of COBOL specifications in programming manuals or similar
publications.

<sup>1</sup> FLOW-MATIC™ is the trademark of a product supplied by Sperry Rand Corporation. This information is given
for the convenience of users of this document and does not constitute an endorsement by ISO or IEC of the product
named.

<sup>2</sup> IBM is the trademark of International Business Machines Corporation. This information is given for the
convenience of users of this document and does not constitute an endorsement by ISO or IEC of the product named.

## License

Until the owner chooses the suite's own license (kb/Work PB3159), this folder is under the repository's license.
