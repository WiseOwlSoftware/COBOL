**2026-12-10, step 3 of change 4 (measurement). The EventSource switch below is measured, not taken: it changes every user's program, a product decision for its own note.**

Conformance host, by CPU seconds of the process tree (`process_job` accounting, filter per class, store warm, box 80 % loaded by other agents, so
each figure is good to about 15 %): `ConformanceSuiteTests` 1,245 before and 1,063 after the change below (7,886 accepted programs = 1,012 of it; the 12,903 refusals
are 63, 5 ms each); NIST 181 warm (308 cold); `BothRunners*` replay about 257 beyond the shared judging.
A judged accepted program costs 128 ms of CPU: 56 ms is the child `dotnet prog.dll`, about 10 the launch in the parent, the rest the harness.

The child: a null C# console app is 52 ms of CPU; the hello program was 77. `DOTNET_JitStdOutFile` shows 12 FullOpts `InvokeStub_EventAttribute.*` methods and the
EventSource machinery at start. `System.Diagnostics.Tracing.EventSource.IsSupported=false` in the program's runtimeconfig: 77 to 56-58 ms (30 runs, two pairs).
No other knob moved it (`TieredPGO=0`, `TieredCompilation=0`, `gcConcurrent=0`, `GCgen0size`, `GCHeapHardLimit`, `TC_BackgroundWorkerTimeoutMs`: each within 4 ms; `ReadyToRun=0`: 275). With the switch, the program is 6 ms above a null app.
Not taken into the product here: writing the switch from `AssemblyPackager.WriteRuntimeConfig` for every run unit would shorten every COBOL program's start by a quarter and leave `dotnet-counters` with no managed counters of a run unit (neither the runtime nor generated code defines an EventSource). That trade is the product's, decided in its own note; measured, warm `ConformanceSuiteTests` went 1,245 to 1,063 CPU s (-15 %).

Admission: the gate cap is 2 (`gate_slot.DEFAULT_SLOTS`, decision kb/Work PB7002): at about 5,000 CPU s a gate (5,242 measured at `38b4bd0b15`; 4,678 with the EventSource switch, which is not taken), the floor on 32 processors is N x 156 s, 312 s at 2 and 470 s at 3.

Not done: Unit classes through the compiled-program store (the store lives in the Conformance project only; the compile-heavy Unit classes need the parse tree and the PDB, which an entry does
not hold; 190 CPU s of 1,814 serial, so at most 3 % of a gate for a store move); profiling the harness's 60 ms per judged program (EventPipe sampling by environment gave no managed stacks; `dotnet-trace collect -p` is the next tool).
