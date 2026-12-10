## Entry 4541 — 2026-12-08 16:18 PST — PB6938: the program differential's harness key leaves the paths no carried case reads, and the growth report prints the carried fraction; PB6936: on a compiler change, preflight also runs the Conformance classes that compile programs held in their own source

### PB6938: the program differential's harness key leaves the paths no carried case reads, and the growth report prints the carried fraction

**The defect.** The program differential (kb/Work PB4333) carried 0 Conformance cases in 29 of 35 gates: a case is carried
only from a pass recorded at the same harness key, and the key folded every input classed `everything`, which most landings
moved.

**Measured first.** Over the 50 first-parent landings to `0e2a861d0c`, the harness key moved in 22. By path: the runtime
11, `conformance-suite/` outside the case folders 7 (`wiseowl/points-inputs.json` 6, `measurements/` 5,
`wiseowl/status-reads/` 5, `baselines/` 4, `harness/*.py` several), the Conformance project 4, `tests/_shared/` 4,
`Directory.Build.props` 2, `tests/nist/` 1, and the differential's own inputs 1.

**The fix.** A fourth class, `uncarried` (`buildgraph.DIFFERENTIAL_CLASSES`), for a declared input that no carried case
reads, which is in neither key. The two carried theories judge in process and read only the manifest, the files an entry
names, the adapter and the profile. A generator input reaches them only through the manifest, which the key and the digests
already cover. Re-classed: the compiler-neutral runner and its modules, the suite's baselines, measurements, points and
status-read records, `measured-scope.json`, `implementor-defined.json`, the NIST corpus, the differential goldens, the
construct catalogue, the doc facts and the guard scripts. The adapters and profiles stay `everything`. With this, the key
moves in 15 of the 50 landings. The Conformance project and `tests/_shared/` stay `everything`: every class shares one host
process with the carried theories, and together they cost 3 landings of the 50. `buildgraph._differential` refuses
`uncarried` for the project, a C# source or any `@build` input, which makes that reason a drift rule.

**The carried fraction.** Every gate whose differential made a selection now writes a differential sample
(`gate_growth.record_differential`), whatever its verdict. `gate_growth.py status` prints
`=== PROGRAM DIFFERENTIAL: carried C of D carriable cases ... ===` beside the trigger line, so a key that stops recurring
shows up in every session's probe.

**Tests.** `scripts/selftests/gate/test_differential.py` gains an arm where a change to only `uncarried` paths carries all
five planted cases at the same key, and one where an adapter change runs the whole population. Two more arms check the
differential samples and the refusal of `uncarried` over the project, `tests/_shared/` and the runtime. The `uncarried`
arm goes RED when `conformance-suite/harness/` is put back to `everything` (mutation checked). The `gate_growth`
self-test gains the record, prune, line, status and corrupt-file arms. DESIGN-test-build-ci.md section 3.14.13 describes
the class, why it was added and the sample.

### PB6936: on a compiler change, preflight also runs the Conformance classes that compile programs held in their own source

**Mechanism.** PB6912 step 4b reported READY on three things: the conversion oracle, which reads only the suite; its
hand-picked targeted tests; and `preflight.py`, which runs the declared classes and the drift classes governing the diff.
None of them compiles a program held in a test's own source. Its first whole gate went RED on
`ExternalRepositoryResolutionTests.AnEntryNamingAClassNoEntryPublishes_IsRepo11` (PB6927).

**Fix.** The trigger is a committed path the Conformance target reads that its program differential (build_targets.json)
does not class `case` (`reaching_paths`): the compiler, the runtime, the harness and the build. Review R1-1 widened it from
the compiler alone, because those classes run their programs on the runtime and the oracle's digests leave it out. On such a diff `preflight.py` lists the built Conformance
assembly after the build, using the gate's own `Host.listing`. It runs every listed class (`compile_through`) except two
kinds:
- the suite's partition classes, whose cases are the two theories the program differential carries;
- BothRunnersVerdictDriftTests (`SUITE_JUDGEMENT`), which judges every suite test in process, the same work the theories do.

The two theories are now stated once, in `gate_differential.CARRIED_THEORY`, and `FAMILIES` is built from the same parts.
A class that holds a carried theory's case beside another case raises an error naming it. A failed listing is RED. Each
host's wall time is printed.

**Re-probe and proof** (the whole preflight, run on temporary branches, each diffed against the pre-landing base 0e2a861d0c):
- First shape, at 28d0c7f29f, the suite judgement included: RED on REPO-11. The Conformance host took 729 s on a host the
  self-tests read as 100 % busy, and BothRunnersVerdictDriftTests was 8,208 of 21,102 s of class time. That is over the
  note's 8-minute line, so the suite judgement left the run.
- Final shape, at 28d0c7f29f: `=== PREFLIGHT: RED - 1 of 574 class(es) red: ...ExternalRepositoryResolutionTests`. The
  Conformance host took 149 s, 3 min 27 s whole.
- Final shape, at ba1c96b731: `=== PREFLIGHT: GREEN - 574 class(es) of 4 target(s) passed`. The Conformance host took
  226 s, 4 min 19 s whole.

The note also proposed narrowing by each class's declared inputs. That has no source: build_targets.json declares inputs
per target, not per class.

**Tests.** `scripts/selftests/preflight/test_verdict.py` gains three cases:
- case 09: the trigger is the differential's class (compiler yes; runtime, a test, a script no);
- case 10: the selection drops the suite partitions and the suite judgement, keeps a truncated row's class, and fails loudly
  on a mixed class and on a listing with no other class;
- case 11: a listed class's red is named, a failed listing is RED, and a failed build lists nothing.

Docs: `cobol-implementer.md` rule 8, the dispatch-spec template and DESIGN-test-build-ci.md §3.14.15.

