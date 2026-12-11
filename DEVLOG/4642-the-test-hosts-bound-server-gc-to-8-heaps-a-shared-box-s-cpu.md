## Entry 4642 — 2026-12-10 16:26 PST — The test hosts bound Server GC to 8 heaps: a shared box's CPU is the gate's cost

Fable tooling review change 4, the second landing (the first, one compile per carried program, is `pending-pb6988-pb6989-one-compile-per-program.md`).
The goal is a gate's test phase under 6 minutes at the median; the previous landing measured that a gate costs about 5,600 CPU seconds
and that the 981 s median is mostly the box's load, so this one went to the largest leg, Unit (38 % of the tests).

Measured first. The Unit leg on one thread (`xUnit.ParallelizeTestCollections=false`) is 46,193 cases in 1,284 CPU seconds; the
per-class list (kb/Work PB6988, the addendum of this date) has no class above 10 %, and the earlier gate's long per-class wall times
(`ConstantFoldDifferentialTests` 1,365 s of 57 cases; the three Listing classes 284 s each; the file-lock tests 246 to 577 s) are the
same tests waiting on a contended host: serial they cost 38 s, 57 s once for all three, and 21 s. So no class is expensive for a reason
a class-level fix would remove (no sleep, the product compilation the three Listing classes need is already made once), and the leg's
excess over its serial cost is the host. On all 32 processors the same leg took 1,480 to 1,670 CPU seconds in 190 to 220 s on a quiet
box and 2,109 CPU seconds in the gate's accounting beside other gates; two readings taken under heavy outside load were 2,525 and
7,849. The cause is Server GC's default of one heap per logical processor: its 32 GC threads spin between collections when the
processors are busy.

The fix is the one runtime setting: `System.GC.HeapCount` = 8 in every test host (`tests/Directory.Build.props`), held by
`GateLegAudit.AssertTestHostConfiguredForServerGc` (the host's runtimeconfig must carry Server GC and a heap count of 1 to
`MaxGcHeapCount`, 16), and DESIGN-test-build-ci.md section 3.14's Server GC paragraph states it. The same assembly and pass set, legs
run at once: one leg 1,480 to 1,670 CPU seconds either way (4, 8 and 16 heaps equal; a workstation GC 1,915 CPU seconds and 559 s);
two legs 1,816 and 1,840 CPU seconds in 233 s with the default, 1,457 and 1,471 in 207 s with 8 heaps; four legs 1,931 (mean) in 360 s
against 1,353 in 312 s: 30 % less CPU and 13 % less wall under the load a gate meets. An explicit heap count also turns DATAS off
(a probe's `GC.GetConfigurationVariables`: default HeapCount 32 and GCDynamicAdaptationMode 1, with the setting 8 and 0), and the
props and the design paragraph say so; their first wording quoted a loaded default reading against a quiet 8-heap one, which the
branch review caught (R1-1) and the controlled pairs above replaced.

Not done, with the measurements in the PB6988 addenda: the runtime built-bits key (of the 163 first-parent landings, 32 touched the
runtime and 8 of them only comments or whitespace, 5 %: about 45 CPU seconds a gate; not worth a key mechanism), the closure
classification, a cap other than three gates (the arithmetic is in the report), and the classes that compile COBOL per case.

Self-review. Architecture: one knob in the one props file, one audit holding it. Full code: the audit reads the runtimeconfig value as an
AppContext datum (an int, or a string the host may hand back), absent fails. Performance: this is it. Duplication: none. Sweep:
every test project inherits the props but the Benchmarks and BenchmarkDotNet projects, which stay as they were.

