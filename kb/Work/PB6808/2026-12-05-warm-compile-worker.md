**2026-12-05, the open half of PB6808 landed on branch `pb6808-warm-worker`: a warm compile worker (`cobol serve`) that `conformance-suite/harness/run.py` sends the WiseOwl adapter's compile and flag operations to. The cold-start half (ReadyToRun, PGO off) is the other branch, `pb6808-compile-cold-cost`; the two are independent and both are needed.**

**What it is.** `cobol serve` answers one JSON compile request per line (`args`, `cwd`, `env`) with one JSON answer per line (`exit`, `stdout`, `stderr` as base64 bytes), one request at a time, under the request's own working directory and EXACTLY its environment, restored afterwards. The compiler reads those two process-global inputs only through `CompilationInputs`, so the isolation is complete. `--run` and a nested `serve` are refused (64): a program always runs as its own process. `run.py` holds `--compile-workers` workers (default a quarter of `--jobs`, at least one; 0 is the cold path). A worker that dies or hangs ends only its request (NO VERDICT, the reason says the worker ended) and is replaced. A flagged test's control is compiled once per (edition, control) per run. Design: DESIGN-test-build-ci.md §3.20, DESIGN-conformance-suite.md §5.

**Measured (Debug, loaded host, `--jobs 8`, two of the family's 32 shares of 62 tests each; CPU summed over the process tree through a Job object).**

| run.py | share 0 wall / CPU | share 1 wall / CPU |
|---|---|---|
| before: `origin/main`'s harness, a cold compile per program | 59.5 s / 239 s | 40.9 s / 256 s |
| this harness, `--compile-workers 0` (cold path, control memo) | 38.8 s / 244 s | 40.9 s / 253 s |
| this harness, warm workers | 19.8 s / 45.5 s | 22.1 s / 49.4 s |

CPU falls to a fifth (3.9 s to 0.75 s a test). The complete test `BothRunnersVerdictDriftTests_P0` and `_P1` (run.py through workers, then the in-process judge) ran 65 s each, against the merge group's median of 368 s and 325 s (`tests/_shared/test-weights.json`; a different host and load, so not a like-for-like figure). A worker holds 177 MB after its first compile and 235 MB after 60.

**Verdicts.** The differential over every compile of the four suites, the wiseowl diagnostics population and the NIST corpus (cold process against warm worker, same working directory, exit status, both streams and the hash of every file written): RESULT_DIFFERENTIAL

**Sites:** `src/WiseOwl.Cobol.Cli/CompileWorker.cs`, `src/WiseOwl.Cobol.Cli/Program.cs`, `conformance-suite/harness/run.py`, `conformance-suite/harness/config.py`, `conformance-suite/adapters/wiseowl.json`, `docs/rearchitecture/DESIGN-test-build-ci.md`, `docs/rearchitecture/DESIGN-conformance-suite.md`, `docs/manual/user-guide/command-line.md`, `README.md`, `tests/WiseOwl.Cobol.Tests.Unit/CompileWorkerTests.cs`, `tests/WiseOwl.Cobol.Tests.RepoDrift/CompileWorkerDriftTests.cs`.

**Still open (named, not done).** (1) PB6807's child slots: `WorkerPool.request` must hold one slot per request once that branch lands (§3.20). (2) `scripts/guard-compile.sh` starts a cold `cobol --nist` per program. (3) The NIST gate runner (`NistRunner`) and `ConformanceSuiteRunner` already compile in a warm host, so they needed nothing; the remaining cost of the family is each program's own run (`dotnet prog.dll`) and the in-process judge of the same tests, which the second lever of the analysis (one keyed target for the runner logic) would remove, a recorded decision, not a quiet skip.
