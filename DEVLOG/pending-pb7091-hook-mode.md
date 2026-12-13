## Hooks tracked 100644 are skipped by Linux git: the two hooks fixed and an audit over the index mode

Pull request #2746 (train 20261213T002418Z: PB7079, PB7083, PB7078) bounced from the merge queue twice. Both merge-group runs
(49055416390, 49056857341) failed one self-test, `scripts/selftests/hooks/lease_commit_guard/test_guard.py`: "git's pre-commit
hook refuses the mid-gate commit: hint: The '.githooks/pre-commit' hook was ignored because it's not set as executable."
`git ls-tree HEAD .githooks/` showed `.githooks/pre-commit` and `.githooks/pre-merge-commit` at 100644 and `.githooks/pre-push`
at 100755. Windows ignores the mode, so the local gate was green; Linux git refuses to run a hook that is not executable.

The fix is `git update-index --chmod=+x` on both hooks. The root is a new audit, `scripts/hook_modes.py --check`
(`HOOK MODES`, in the gate's `tree` group, CI's `audits` job and `battery.sh`), which reads the index with `git ls-files -s --
.githooks` (Windows reports it correctly) and is RED for any tracked hook whose mode is not 100755 and for an enumeration that
finds no hook. Its self-test `scripts/selftests/hook_modes/test_rules.py` plants a 100644 hook in a scratch index and expects the
refusal, a 100755 set GREEN, and no hook or no git RED. No broader "run by shebang" set exists in the repository, so none was
invented. Kb/Work PB7091.

Verdicts: hook_modes self-test GREEN and lease_commit_guard self-test GREEN (self_tests.py --only); `hook_modes.py --check`
GREEN on the fixed index.
