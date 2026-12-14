# PB7079 — the lease's own self-test was red inside a gate: it took its caller's environment for an empty one

**What happened.** The fourth gate of the second integration (run 000004-20261214T025721Z at c9ae7ac929) ran every
test host green (Conformance 31,108 of 31,108, Unit 46,173 of 46,173, RepoDrift 351 of 351, Characterization 39 of
39) and 155 of 156 self-tests, and ended RED on `scripts/selftests/worktree_lease/test_lease.py`:
`FAIL its release gives the lease back and the environment with it` (12 cases, 59 expectations, 1 failed). The file
had passed in every hand run, and the gates before had reused a hand run's PASS: this was its first run as the child
of a gate since the gate became a taker of the lease.

**Root cause.** A gate holds its worktree's lease for its run and presents it to its children
(`worktree_lease.Held` sets `WISEOWL_COBOL_LEASE` in the gate's process). `Held.release` puts the variable back as it
found it, so a hold taken by a child of the gate ends with the gate's id presented again. The case asserted that the
variable is absent after the release, which is true only of a process that presents no lease when it starts. The code
is right; the case took its caller's environment for an empty one. Its sibling `test_job_lease.py` already begins
each world by dropping the variable ("the cases' own process presents no lease").

**Reproduced.** `WISEOWL_COBOL_LEASE=L-x python scripts/self_tests.py --only scripts/selftests/worktree_lease/test_lease.py`
on the code before the fix: the same one expectation fails. Without the variable: green.

**Fix.** `test_lease.py`'s `_world` drops the variable, as its sibling does, and the case now holds both ends of the
rule: with no lease presented the release leaves none; as the child of a run that presents a lease, the hold presents
its own while held and the release presents the outer run's again. The three other self-tests that name the variable
(`test_guard.py`, `test_job_lease.py`, `test_train_lane.py`) ran green inside that gate.

**Proof.** The file alone, green both ways: `=== SELF-TESTS: GREEN — 1 ran in 17s` with no lease presented, and
`=== SELF-TESTS: GREEN — 1 ran in 7s` with `WISEOWL_COBOL_LEASE` set in the caller's environment.

**Sites:** `scripts/selftests/worktree_lease/test_lease.py` (`_world`, `case_b_gate_nests_and_writes_back`).
