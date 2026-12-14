# PB7147 — built: a git child is placed where git resolves it, and one outside the run's directories is refused

## What is built

- **A git child's path arguments are recorded from the directory git resolves them in** (the tracer's `subprocess.Popen`
  hook in `scripts/self_test_inputs.py`): the child's own directory, then each leading `-C` pair, each given from the one
  before it. `git -C <a scratch repository> add README.md`, run from the repository, is no read of the repository's
  `README.md`.
- **A git child in a directory that is neither the repository nor the run's scratch is UNKEYED**, named with its
  directory (the trace's `O` record, `self_test_inputs.OUTSIDE`). The runner names the run's own directories to the
  tracer (`traced_env`'s `scratch`, from `self_tests.run_one`): the run's scratch and the temp directory the self-test
  is handed. This closes the addendum beside this file: a Windows-form path is absolute on Windows and was recorded
  nowhere there, and relative on Linux, where it was refused as a command the grammar does not declare. It is now
  refused on both, for the reason that holds on both.
- **The two workarounds are gone.** `scripts/settle.py`'s `_git` no longer explains an argument order chosen for the
  tracer, and `scripts/selftests/orchestrator/ready/test_ready.py` writes its work file as `README.md` again, the name
  that produced the recorded false red.

## What the first whole run under the rule found

`python scripts/self_tests.py` on Windows: 300 of 302 green, 2 red.

- `scripts/hooks/test_forbidden_commands.py`: 8 UNKEYED READs. The hook under test resolves a directory named on a
  command line by running git in it, and the cases named host directories their comments called "directories that
  exist nowhere": `/e/Sites/wiseowlsoftware.com`, `/e/claude-skills`, `/x/scratch`, `/e/COBOL/no-such-directory`. Two
  of them are real repositories on this box, so the self-test ran git in them and its verdict depended on their state.
  Each case now names a path under the test's own scratch directory that is never created.
- `scripts/scratch_repo.py --self-test`: the fixture's audit refused the new arms of the tracer's own self-test, which
  started git themselves. They drive git through `ScratchRepo`, with the temp directory the runner would hand them.

## Proof

- `python scripts/self_test_inputs.py --self-test`: `self_test_inputs.py --self-test: ALL GREEN`.
- Two mutations of the tracer, each restored after: a path argument recorded from the child's own directory turns two
  arms red (the scratch repository's argument, the `-C` pairs inside the repository); a git child outside every owned
  directory left unrecorded turns two arms red (the outside directory, the one-host path form).
- `python scripts/scratch_repo.py --self-test`: `scratch_repo self-test: all checks OK`.
- `python scripts/self_tests.py --only scripts/hooks/test_forbidden_commands.py`: `=== SELF-TESTS: GREEN — 1 ran in 59s`.
- `scripts/selftests/orchestrator/ready/test_ready.py`, with the recorded name restored, was green in the whole run.
