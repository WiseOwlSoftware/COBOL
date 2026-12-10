**2026-12-10, measurement by the operator lane (account 2), second landing of change 4.** What the Unit leg costs, per class, and why a
shared host makes it cost more.

1. The leg by class, one thread (`-- xUnit.ParallelizeTestCollections=false`, 46,193 cases, 1,284 CPU seconds, 1,236 s of wall: the
trx test-seconds are the CPU of one thread). The leaders: `SequencePointCoverageDriftTests` 115 s (375 NIST programs, each a
whole `CompilerDriver.Compile` and a PDB read), `IdentificationAnswerDriftTests` 57 s (the one Roslyn compilation of the compiler's
own sources, with its source generators, that `NameTableOwnershipDriftTests` and `NameTablesReportNothingDriftTests` share: it is
made once per test host, 124 CPU seconds in a filtered run, the host's discovery of 8 included), `HostEntryShapeDriftTests` 41 s,
`ConstantFoldDifferentialTests` 38 s (each theory row compiles and runs one large program twice), `ReferenceOccurrenceDriftTests`
37 s, `ReservedEntryNameDriftTests` 33 s (1,200 check-only compiles). No class is more than 10 % of the leg, and a read of the three leaders found no sleep and no compile a class-level share would
remove (the product compilation is already shared): the earlier gate's per-class wall times (`ConstantFoldDifferentialTests`
1,365 s of 57 cases, the three Listing classes 284 s each, the file-lock tests 246 to 577 s) are the SAME tests waiting on a
contended host, not their cost. The file-lock posture tests and the process-boundary tests wait on child processes and locks;
their CPU is small.

2. The same leg on all processors (the default host, one gate of it) is 1,480 to 1,670 CPU seconds in 190 to 220 s of wall on a
quiet box, against the 2,109 the gate's job accounting recorded beside other gates. The difference is the host: Server GC makes one
heap per logical processor, and the GC threads of 32 heaps spin between collections when the processors are contended. Measured on
this box with the same assembly and the same pass set (`dotnet test <dll>`, CPU of the process tree from `process_job`):

| legs at once | GC heaps | CPU s per leg | wall s |
|---|---|---|---|
| 1 | 32 (default) | 1,477 / 1,667 | 217 / 193 |
| 1 | 8 | 1,488 / 1,697 / 1,656 | 209 / 201 / 190 |
| 1 | 4, 16 | 1,638, 1,630 | 215, 199 |
| 1 | workstation | 1,915 | 559 |
| 2 | 32 | 1,816 and 1,840 | 233 |
| 2 | 8 | 1,457 and 1,471 | 207 |
| 4 | 32 | 1,931 mean (1,900 to 1,973) | 360 |
| 4 | 8 | 1,353 mean (1,301 to 1,388) | 312 |

On a quiet box the heap count changes nothing; under two legs it saves 20 % of the CPU, under four 30 %, and the wall falls with
it (11 %, 13 %). Two readings taken while the box carried other gates, 7,849 CPU seconds in 520 s and 2,525 in 268 s, are the
same effect at a heavier load. The Conformance partition class `ConformanceSuiteTests_P6`, one leg: 111 CPU seconds and 174 s
default, 92 and 127 s with 8 heaps. The setting is `System.GC.HeapCount` in every test host's runtimeconfig
(`tests/Directory.Build.props`), held by `GateLegAudit.AssertTestHostConfiguredForServerGc`.

3. What stays: after the GC setting the leg is 1,300 to 1,700 CPU seconds. A further cut needs the programs the compiling
classes build (`SequencePointCoverageDriftTests`, `HostEntryShapeDriftTests`, `ConstantFoldDifferentialTests`) to come from the
compiled-program store, or the sweeps that compile the compiler's own sources (about 100 CPU seconds once per host) to keep a pass at
the sources' content key: a mechanism of its own per class, not a share. Not done here.
