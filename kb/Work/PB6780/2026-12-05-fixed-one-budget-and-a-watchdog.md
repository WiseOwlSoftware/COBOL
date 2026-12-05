# PB6780: fixed, with one budget and a watchdog (2026-12-05, account 1)

This file stands beside the note (CLAUDE.md rule 8). It closes the note.

**What changed.**
- `scripts/hooks/forbidden_commands.py`. No git read has a limit of its own any more. The first git read of a push's rules
  starts a watchdog (`_start_watchdog`), timed from the hook's start (`GUARD_BUDGET_S`, 20 s, inside the 30 s settings.json
  timeout). When the budget runs out before the hook has decided, the watchdog refuses the command (`_out_of_time`, exit 2,
  naming PB6780). A git that cannot be started refuses too. So a slow git is never read as "destination unknown, not this
  repository", from any directory, and the harness's own kill never decides: a killed hook is not a refusal.
- `scripts/hooks/git_pre_push.py`. `_git` raises `GitDidNotAnswer` on a timeout or an unstartable git, and `scan` and
  `pre_push` refuse on it. While writing the fix I found the same mistake in three more places in the scan, each reading
  "no answer" as a "no":
  - a timed-out `rev-parse --verify` dropped a source as naming no commit, so the scan returned [] and the push passed;
  - a timed-out `cat-file -t` read a stamped tag as no tag;
  - a timed-out `push.followTags` read as false.
  All three are fixed by the one exception. `git_batch.blobs` has no timeout, but inside the hook the watchdog bounds it.
- The self-test sets `WISEOWL_COBOL_GUARD_BUDGET_S=240` for every case, so no verdict depends on host load. Five new cases
  pin the budget: a push that finds the budget spent is refused naming PB6780; `git status`, `echo` and `git log` are never
  timed; an unreadable budget falls back to the default. `test_pre_push.py` gains `case_da_git_that_does_not_answer`. Its
  injected stall on `rev-parse --verify` FAILS on main's `git_pre_push.py` and passes here. Main's hook fails the budget case
  (exit 0, `404/405`).

**Measured.** `test_forbidden_commands.py` 405/405 GREEN in 31 s; `test_pre_push.py` PASS (9 cases, 24 expectations); a
non-push call of the hook runs in 0.07 s (the watchdog and `threading` are reached only by a push).
