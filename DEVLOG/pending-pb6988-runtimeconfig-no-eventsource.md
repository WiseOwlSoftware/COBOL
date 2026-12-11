## A run unit starts without managed EventSource: 20 of 77 ms of CPU per program, a seventh of the Conformance host

Fable tooling review change 4, third landing. The Conformance host is half a gate's CPU, and most of that is a `dotnet prog.dll` per judged program (7,886 of them in the suite alone, 1,012 CPU
seconds at 128 ms each). Measured: a null C# console app costs 52 ms of CPU, the compiled hello program 77; the JIT list of the hello program showed the
EventSource attribute stubs (twelve FullOpts methods) and the event source start-up. `AssemblyPackager.WriteRuntimeConfig` now writes
`System.Diagnostics.Tracing.EventSource.IsSupported: false` into every program's runtimeconfig: 56 to 58 ms, 6 above the null app (30 runs a pair, two pairs). No other runtime knob moved it by more than
4 ms. Warm `ConformanceSuiteTests` went from 1,245 to 1,063 CPU seconds (-15 %), the whole 20,790 cases. Product consequence recorded in DESIGN-backend-abstraction.md section 2.1: `dotnet-counters`
shows no managed counters of a run unit; the native EventPipe provider is unaffected; the runtime and generated code define no EventSource. `EmittedGlobalNameDriftTests` lists the switch name as not emitted C#.

Not done, with the numbers in kb/Work PB6988's addendum of this date: Unit classes through the store (the store is the Conformance project's; at most 3 % of a gate), and the harness's 60 ms per judged program, which needs a sampling profile.

Self-review. Architecture: one place writes the runtimeconfig. Full code: the JSON stays valid (raw interpolated string, `false` literal). Performance: this is it. Duplication: none. Sweep: the other runtimeconfig writers (`grep runtimeconfig src`): only AssemblyPackager.

Admission: the gate cap (`gate_slot.DEFAULT_SLOTS`) is 2, the coordinator's decision of 2026-12-10 (a gate costs about 5,000 CPU seconds on 32 processors, so N gates testing at once take at least N x 156 s: 312 s at 2, 470 s at 3, against the 360 s limit). The self-test arms read the constant; the DESIGN-test-build-ci.md section 3.14.6 and MANDATORY-PRACTICES I1 state it.
