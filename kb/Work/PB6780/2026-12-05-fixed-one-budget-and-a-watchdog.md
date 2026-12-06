# PB6780: fixed, with one budget and a watchdog (2026-12-05, account 1)

This file stands beside the note (CLAUDE.md rule 8). It closes the note.

**What changed.**
- `scripts/hooks/forbidden_commands.py`. No git read has a limit of its own any more. The first git read of a push's rules
  starts a watchdog (`_start_watchdog`), timed from the hook's start (`GUARD_BUDGET_S`, 15 s, inside the 30 s settings.json
  timeout, the rest left for the interpreter's start). When the budget runs out before the hook has decided, the watchdog refuses the command (`_out_of_time`, exit 2,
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

**A fail-open hunt on the first commit (9277c58b8a) found more on the same path, all fixed in the second commit.**
Report: brent-tools:silent-failure-hunter. Scratch: `E:\COBOL-coord\scratch\review-pb6780\`.
- **Present before PB6780, reproduced.** An UNKNOWN destination was read as "elsewhere". A push redirected by `--git-dir` or
  `GIT_DIR` to a clone of this repository, run from another directory, passed unscanned. git's own pre-push hook does not
  run for it either, because `core.hooksPath` is relative. Rule 2c now refuses any push whose destination it cannot
  determine. The one exception is a directory that does not exist under another repository's name: neither the shell nor
  git can run there, so it publishes nothing. New cases: `[redirected]` x2, which FAIL on main's hook.
- **New in the first commit: any exception in a push's rules exited 1.** Examples are an ImportError in the scan's modules,
  an OSError from `git_batch`'s process start or temp file, and an undecodable git line. Claude Code then runs the push.
  Rules 2b and 2c now run through `_fail_closed`, which refuses on any exception. The rest of the hook keeps its policy:
  anything unparseable passes.
- **Hardening.**
  - The budget is kept within 0 to 600 s: `inf` overflowed `threading.Timer` and left no watchdog.
  - The default is 15 s.
  - `_out_of_time` exits in a `finally`, so the exit runs even when writing the reason fails.
  - A timer thread that cannot start refuses the command.
  - `_git_out` decodes with `errors="replace"`.
  - A new case, `budget=0.1`, goes through the watchdog's own thread; it FAILS on main's hook.
- **Not changed, recorded.** The watchdog needs the GIL. A stamp regex that backtracked badly inside one C call could hold
  it past the 30 s kill. No such regex is known; this is the mechanism only. Measured after the fix:
  `test_forbidden_commands.py` 408/408 GREEN; main's hook 404/408 on the same file.

**Round 2 of the hunt (on 4c54b3274e) found the second commit's own exception exploitable. Fixed in the third commit.**
Scratch: `E:\COBOL-coord\scratch\review-pb6780-r2\`.
- **The "directory does not exist" pass.** The hook reads the disk before any step of the line runs. So
  `git -C d init && git -C d remote add origin <this> && git -C d push …`, `git clone <this> d && cd d && … && git push`,
  and `HOME=x; cd ~/clone; … git push` (the shared parser expands `~` from the hook's own home) each pushed from a directory
  the hook judged absent. Exit 0, and git's own pre-push hook does not run in a new clone. The pass is gone: every unknown
  destination is refused, with a message that says to push as its own command. Refusing costs nothing where the directory
  never appears. New cases: `[made by the line]` x2. The three old cases that pushed from directories that do not exist
  (a relative submodule, a path with a space, in Bash and PowerShell) now push from real scratch repositories, so each case
  keeps its intent.
- **`_fail_closed`** re-raises only exit code 2 (`block()`). Any other `SystemExit` from a module the rules read refuses.
- **The budget** is kept within 0 to 25 s, so the watchdog always decides before Claude Code's 30 s kill. Only
  `WISEOWL_COBOL_GUARD_SELFTEST=1` (the self-test, which runs the hook outside that kill) raises the ceiling to 600 s.
- **Measured:** `test_forbidden_commands.py` 410/410 GREEN; main's hook 404/410 on it (the six new cases);
  `test_pre_push.py` PASS. An ordinary push of this branch from its own worktree passes the hook in 0.5 s.
