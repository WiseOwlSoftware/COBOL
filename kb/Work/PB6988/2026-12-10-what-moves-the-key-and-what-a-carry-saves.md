**2026-12-10, measurement by the operator lane (account 2), with PB6989.** Two readings change the plan of this note.

1. What a carry saves. After PB6989 the capture compiles each carried program once and the host restores it, so a carried case
saves only the host's work on it: for an accepted program, its own run, a `dotnet <dll>` process of about 85 ms of CPU
(7,886 programs, about 670 s of the 1,067 s the host spends on the carried theories), and for a refusal about 10 ms. A gate that
finds a pass at its key saves roughly 900 CPU seconds of a gate's roughly 5,600 (Conformance 2,929, Unit 2,109, RepoDrift 426, the
capture 130): about 16 %, not the 3x of the wall times that motivated the note (those carried the capture's second compile and
its contention with the host, which PB6989 removed).

2. What moves the key (the 159 first-parent landings to `0af7262c91`, `Differential.class_of` over each landing's changed paths):
56 moved it. By path: runtime sources 32, Conformance test sources 31, `tests/_shared/` 18, the differential's own inputs
(`scripts/build_targets.json` 7, `scripts/buildgraph.py` 4, `scripts/gate_differential.py` 3), `Directory.Build.props` 5, other
build inputs 6. Only 14 of the 56 move it by Conformance test sources or `tests/_shared/` alone. So the closure classification of
step 1 of the fix would turn about 9 % of landings (14 of 159) from a keyed gate into a carried one, worth about 80 CPU seconds
per gate on average, for a drift test over a reference graph. The runtime's 32 landings are the larger cost and a real one: a
runtime change changes what every carried program runs on.

Revised order: (a) keying the runtime on its built bits (step 2) is the remaining lever on the key, since a comment or a
`PublicAPI` text change then keeps it; measure first how many of the 32 runtime landings changed no built bit (the
comments-only sweep is one). (b) The closure classification (step 1) is not worth its drift test at 80 CPU seconds a gate
unless (a) leaves it the largest mover. (c) The larger lever is not in this note: the Unit leg is 2,109 CPU seconds, 38 % of a
gate's tests, and reruns whole at every compiler change; `SequencePointCoverageDriftTests` (375 cases), `ConstantFoldDifferentialTests`
and the file-lock posture tests lead it by test-seconds (the trx of a gate's run directory carries the per-test durations).
