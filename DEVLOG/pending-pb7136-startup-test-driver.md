## The supervisor's self-tests take their command line from one place and end any landing driver they leave (PB7136)

The host held 52 landing drivers left by self-test runs. Twelve came from the startup part's `bigstart` case, which starts the
supervisor with an argument list of its own and so missed the rule PB7105 put in `Run-Orch` (no real landing driver unless a case
asks for one): that fix lived in one caller instead of the one place every launch goes through. `testdata/orchestrate_test_lib.ps1`
now configures a supervisor under test in one place, `Get-OrchArgs` for its arguments and `Invoke-OrchEnv` for its environment.
`Run-Orch`, `bigstart` and the lane part's `Run-Lane` take both from it, and the new `test_orchestrate_harness.ps1` fails any part
that builds a supervisor command line of its own or does not end through `Complete-OrchTest`. Every part ends through
`Complete-OrchTest`, which ends a `landing_driver.py` process still running on a coordination directory under the part's root, by pid
with its command line read again, and fails the part with a line naming the case directory and the pid. A driver a case leaves is
a failed self-test and never a quiet process. No Python self-test starts a real driver.

On the base the process itself no longer survives: `ensure` starts the main checkout's `landing_driver.py`, which the self-test's
scratch repository lacks, so each driver the big-start case starts dies at once (the twelve ran on worktrees with the older
`ensure`, which started its own file). The case still made two real `ensure` calls, and with a stand-in script in the scratch
repository the base leaves the driver alive. The first version of the end function read Win32_Process and `Wait-Process` right after
`Stop-Process` and, on a host 100 % busy, said "could not end it" for a driver it had ended; it reads the process handle now.

Witnesses: the base's startup part GREEN in 66.5s with nothing left; the big-start launch with the stand-in on the base leaves
`landing_driver.py --coord <root>\bigstart drive` alive (ended by pid), on the fixed harness leaves no process and no
`landing-driver` directory (`orchestrate self-test (bigstart-replay): 1/1 checks OK`), and the old launch on the fixed harness is
RED (`FAIL: a landing_driver.py process was still running when the part ended: pid 204032, case directory <root>\bigstart (the
harness ended it)`, `0/1 checks OK`); `self_tests.py --only` the startup, lane and harness parts: `SELF-TESTS: GREEN - 3 ran in 55s`,
and the harness part alone once more after its planted leftover took the case name `bigstart`: `GREEN in 18.0s`.
