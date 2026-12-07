**2026-12-07, a defect of the gate's audit phase found by wave 20262354 group c (PB6848 report) and fixed on this branch: when one audit goes RED and the gate stops the rest, a process tree that survives its kill raises, and the exception replaces the verdict.**

**Mechanism.** `Host.audits` (`scripts/gate_host.py`) calls `_Live.stop_all()` after the first RED audit. `stop_all` killed each running process in a loop; `ProcessJob.kill` raises `OSError("process_job: pids [...] of a tree survived its kill")` (`scripts/process_job.py`, `_await`), which aborted the loop at the first survivor (the later processes were never killed) and escaped `Host.audits`. `Gate._audits` (`scripts/gate.py`) then recorded `AUDITS FAILED`, and the lines of the audits that had finished, among them the RED one, were never printed: the verdict named no audit. Repro: gate run 000008-20261207T055406Z's gate.log.

**Fix (this branch).** `_Live.stop_all` kills EVERY running process and raises the collected survivors together after the loop; `Host._stop_the_rest` reports the failure as its own line and lets the phase return the RED reasons; `Gate._stop_hosts` does the same for the test hosts a RED audit stops. Self-test `scripts/selftests/gate/test_host.py` case 04 plants a registered process whose tree survives its kill between two that do not.

**Sites:** `scripts/gate_host.py` (`_Live.stop_all`, `Host.audits`, `Host._stop_the_rest`), `scripts/gate.py` (`Gate._audits`, `Gate._stop_hosts`), `scripts/selftests/gate/test_host.py`.

**Not decided here:** why a tree survived its kill (the pids were a Windows job whose process outlived the wait). The survivor is now reported on its own line; whether the kill itself needs a longer bound (`ProcessJob.KILL_BOUND_S`) is for the next occurrence's evidence.
