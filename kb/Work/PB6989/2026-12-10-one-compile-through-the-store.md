**2026-12-10, landed by the operator lane (account 2), branch worktree-agent-ac2ab080772c8e115.** The capture and the Conformance
host now compile each carried program once.

Mechanism. The capture ran with the compiled-program store off because a hit returned a result whose `Inputs` was empty, so an
observation of a hit could not tell an ambient compile (the environment, the repository, a file outside its directory) from a
plain one. The store already recorded those inputs and verified them on every lookup; the hit now hands them back
(`CompilationInputs.Replayed`). With that, a digest taken from a hit is the digest of the compile it replays (the C# and the
assembly are the bytes the first compile wrote), and `ArchOracle.OracleCase.Digest` takes it through the store: the capture's
compile is the host's compile, whichever asks first. `Observe` (the architecture oracle's whole observation: emit tree, IL)
still compiles for real. The digests no longer decode every assembly's IL, which they never read (7 to 10 % of an accepted
program's compile CPU: 64.8 s to 57.8 and 61.6 s over 493 programs, identical digest files).

The gate runs the Conformance host's plan DEFERRED in every gate (it did so only when a pass set stood): the capture runs in the
host's own thread ahead of it, beside Unit, RepoDrift and Characterization, and the host then finds its programs in the store.
Deleted: the `capture_beside` branch of `Gate.run`, `differential_capture` in `BESIDE`, the `differential_capture_wait_s` timing
and the store-off environment of `Host.oracle_digests`.

Measured (CPU seconds of the process tree from the job's accounting; the 20,789 cases of the carried theories; a quiet box):
old flow capture (store off) 361 s + host over an empty store 1,423 s = 1,784 s; new flow capture over an empty store 472 s +
host after it 1,067 s (20,361 hits) = 1,539 s. A gate over a store that held the accept programs already (run
000002-20261210T172813Z, GREEN, 30,623 of 30,623): the capture made 19,814 digests in 130 s of CPU, Conformance 2,929 s, Unit
2,109 s, RepoDrift 426 s. `gate.py` now records `cpu_s` per host (`runs`) and `differential.capture_cpu_s`.

Not fixed here, found by the measurement: the host's 1,067 s is mostly the programs' own runs (a `dotnet <dll>` process of 85 ms
CPU for each of 7,886 accepted programs, about 670 s; `DOTNET_gcConcurrent=0` and `DOTNET_TieredPGO=0` change nothing), the cost
a carried case saves. PB6988 carries that.

**Sites:** `src/WiseOwl.Cobol.Frontend/Common/CompilationInputs.cs` (`Replayed`), `tests/WiseOwl.Cobol.Tests.Conformance/CompiledProgramCache.cs`
(`TryHit`, `AsksEmitTree`), `tests/WiseOwl.Cobol.Tests.Conformance/ArchOracle.cs` (`OracleCase.Digest`, `Observe`, `Run`),
`tests/WiseOwl.Cobol.Tests.Conformance/ArchOracleDriftTests.cs`, `scripts/gate.py`, `scripts/gate_host.py`, `scripts/gate_legs.py`,
`scripts/gate_verdict.py`, `docs/rearchitecture/DESIGN-test-build-ci.md` (3.14.13), `docs/rearchitecture/DESIGN-architecture-review.md` (4.1).
