# PB6785: fixed. Nothing earlier on the line may write; one key per repository; the configuration's location is a redirect (2026-12-05, account 1)

This file stands beside the note (CLAUDE.md rule 8). It closes the note. Branch `pb6785-push-destination-model`.

Each part is fixed in `scripts/hooks/forbidden_commands.py` as part of the model, not as a special case.
1. **What runs before a push.** `_push_follows_a_writer` runs first in rule 2c, before the destination is read. It refuses a
   push to ANY repository when an earlier step of its line fails `_writes_nothing`. A step passes `_writes_nothing` only if
   it has no output redirection to a file and is one of:
   - a location change;
   - git calls that are all `_READS_ONLY`;
   - a `_PRINTS_ONLY` program;
   - a PowerShell literal piped onward.

   `GIT_CALL_STEP` maps each git call to its step; carrier steps (`cmd /c`, `& { }`, `$( )`) follow their payload, so the
   steps before a push are the ones that run before it. The old `_movers` check, which ran only for a push to this
   repository, is gone. Cost: a push after a commit or a script in ANOTHER repository is now refused too, and is pushed as
   its own command.
2. **URL spellings.** `_repo_key` keys a URL or scp-form remote by OWNER/REPO, whatever the host, port, user or leading slashes
   (`remote:` prefix), and a local path by its resolved path (`path:`). A mirror host costs a scan, never a pass.
3. **The configuration's location.** `HOME`, `XDG_CONFIG_HOME`, `USERPROFILE`, `HOMEDRIVE` and `HOMEPATH` join
   `_GIT_ENV_WORD`. `[Environment]::SetEnvironmentVariable(...)` for any of them is a redirect too.
4. **`--config-env`** is a redirect.
5. **The budget** is kept within 0 and 15 s outside the self-test, so the variable can only lower the default. The watchdog
   names its arm (`ran out while git ran` / `spent before the first git read`). The timer case requires the first and runs at
   a 10 s budget with a 120 s stall, so it can no longer pass by the synchronous arm (lead R2-1 of the PB6780 branch review).

**Measured.**
- `test_forbidden_commands.py` reads 432/432 GREEN on Windows and 432/432 GREEN under WSL Ubuntu, on a fresh copy made with `git init`.
- Main's hook reads 412/432 on it: every one of the 20 new or changed cases fails.
- The new cases are `[destination]` x13, `[destination, PowerShell]` x2, three passing pushes, and four
  `GUARD_BUDGET_S` reads.
- The `[destination]` cases replay each reproduction of the round-3 hunt, against scratch repositories: the URL spellings
  push from STAMPED, because a clean repository's commits pass the scan correctly.
- Changed cases:
  - `QS` now prints instead of running `python`.
  - A commit before a push to another remote is refused.
  - The refusal names the first writing step.
- A push of this branch from its own worktree passes the hook.
