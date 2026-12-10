## Entry 4632 — 2026-12-10 11:44 PST — One compile per carried program: the capture goes through the compiled-program store

Fable tooling review change 4 (the gate's own limit: the 7-day test-phase median was 981 s against 360 s). Measured first, on this
host, with CPU seconds from the job's accounting (wall times on a box that three gates and the fleet share are no measure): a
gate's tests cost about 5,600 CPU seconds (Conformance 2,929, Unit 2,109, RepoDrift 426, the capture 130), and the recent
uncarried gates at a quiet time ran 350 to 410 s, so the median of 981 s is the box's load, not a slow gate; only CPU per gate moves it.

PB6989: every gate compiled the carried families twice, the capture once with the store off for the digests, the host once
again. A hit of the store returned an empty `Inputs`, which is why the oracle could not observe a stored result; the store already
recorded and verified those inputs, so the hit now hands them back (`CompilationInputs.Replayed`) and the capture's digests go
through the store (`OracleCase.Digest`), cold or warm giving identical digest files (493 accepted and 202 refused programs,
`fc /b`). In the gate the capture runs in every gate ahead of the Conformance host, beside the other hosts, so the host's 20,361
compiles of the carried theories are hits (stats.log: hits=20361 in the host of run 000002). The digests also stopped decoding
the IL they never read. Measured over the 20,789 carried cases: capture 361 s + host 1,423 s of CPU before, 472 s + 1,067 s after
(245 s, 14 %); wall 229 s against the host's 325 s alone. Deleted: the capture-beside branch of `Gate.run`, the
`differential_capture` beside slot and timing, the store-off capture environment. The verdict now records `cpu_s` per host and
`differential.capture_cpu_s`.

PB6988: re-read against that. A carried accepted program saves only its own run (85 ms of CPU, 7,886 of them), about 900 CPU
seconds a gate, and 56 of 159 landings move the key of which 14 by Conformance test sources or `tests/_shared/` alone, so the
closure classification would carry about 9 % more gates. The note keeps the order: the runtime's built bits first, and the Unit leg
(38 % of a gate's tests) is the larger lever, named in the note's addendum.

Self-review. Architecture: one mechanism, the store, serves the host and the capture; `Observe` (cold, with tree and IL) is the
architecture oracle's and keeps its own contract. Full code: the hit's inputs are the first compile's, verified by the lookup, so
an ambient compile is still never a digest; the drift test `AnObservation_IsTheSame_WhetherTheStoreIsColdOrWarm` now asserts the
miss, the hit and a real cold compile agree on C#, diagnostics, program bytes and absent probes. Performance: the store write costs
the capture 110 s of CPU on a cold store and saves the host 356 s. Duplication: none added. Sibling sweep: other consumers of a
hit's `Inputs` (`grep "Inputs" tests/`): none read it as empty.

