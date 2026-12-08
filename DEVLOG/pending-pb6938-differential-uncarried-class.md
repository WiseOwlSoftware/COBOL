## PB6938: the program differential's harness key leaves the paths no carried case reads, and the growth report prints the carried fraction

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
