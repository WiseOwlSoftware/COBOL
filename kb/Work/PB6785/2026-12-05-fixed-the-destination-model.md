# PB6785: fixed. Before a push only a location change or a literal print may run; one key per repository; the configuration's location is a redirect (2026-12-05, account 1)

This file stands beside the note (CLAUDE.md rule 8). It closes the note. Branch `pb6785-push-destination-model`.

Each part is fixed in `scripts/hooks/forbidden_commands.py` as part of the model, not as a special case.
1. **What runs before a push.** `_push_follows_a_writer` runs first in rule 2c, before the destination is read. It refuses a
   push to ANY repository when an earlier git call in its own step, or an earlier step of its line, fails `_writes_nothing`.
   A step passes `_writes_nothing` only if both hold:
   - Its text holds no redirection to a file, no expansion and no substitution (`_ACTIVE`: `>` other than a discard to null,
     `$`, a backquote, `%`).
   - It is one of:
     - a location change;
     - a `_PRINTS_ONLY` program (`echo`, `ls`, `dir`, `pwd`, `true`, and the PowerShell equivalents);
     - a PowerShell literal piped onward.

   **No git call may come before a push.** The first fix allowed "read-only" git calls and a longer list of "reading"
   programs. Its branch review got past both, four ways:
   - a redirect joined to its word, `'x'>>.git/config` (R1-1);
   - `uniq a .git/config`, `sort -o` and `printf -vHOME` (R1-2);
   - `git fetch . +wip:topic`, `git -c core.fsmonitor=<cmd> status` and `git log --output` (R1-3);
   - `HOME+=` (R1-4, item 3).

   An allow-list of programs believed not to write keeps leaking, so the list is now only programs that have no option that
   writes.

   `GIT_CALL_STEP` maps each git call to its step. Carrier steps (`cmd /c`, `& { }`, `$( )`) follow their payload, so the
   steps before a push are the ones that run before it. `_movers` and `_READS_ONLY`, which applied only to a push to this
   repository, are deleted.

   Cost: `git status && git push`, `git add … && git commit … && git push` and `git fetch && git push` are refused for
   every repository. Each push goes in its own command.
2. **URL spellings.** `_repo_key` keys a URL or scp-form remote by OWNER/REPO, whatever the host, port, user or leading
   slashes (`remote:` prefix). A local path is keyed by its resolved path (`path:`). A mirror host costs a scan, never a pass.
3. **The configuration's location.** `HOME`, `XDG_CONFIG_HOME`, `USERPROFILE`, `HOMEDRIVE` and `HOMEPATH` join
   `_GIT_ENV_WORD`, as `X=`, `X+=` or the bare name. `[Environment]::SetEnvironmentVariable(...)` for `HOME*`,
   `XDG_CONFIG_HOME`, `USERPROFILE` or `GIT_*` is a redirect too.
4. **`--config-env`** is a redirect.
5. **The budget** is kept within 0 and 15 s outside the self-test, so the variable can only lower the default. The watchdog
   names its arm (`ran out while git ran` / `spent before the first git read`). The timer case requires the first and runs
   at a 10 s budget with a 120 s stall, so it can no longer pass by the synchronous arm (lead R2-1 of the PB6780 branch
   review).

**Measured.**
- `test_forbidden_commands.py` reads 444/444 GREEN on Windows and 444/444 GREEN under WSL Ubuntu, on a fresh copy made with
  `git init`, at the head that answered the review's round 2.
- Main's hook reads 410/444 on it: every one of the 34 new or changed cases fails.
- The new cases:
  - `[destination]` x24 (three for the round-2 discard finding): the round-3 hunt's reproductions and the review's round-1 bypasses, run against scratch
    repositories. The URL spellings push from STAMPED, because a clean repository's commits pass the scan correctly.
  - `[destination, PowerShell]` x2.
  - Three passing pushes, after `echo`, `ls`, `pwd` and a discard to null.
  - A unit push after `cd .` and `echo`.
  - Four `GUARD_BUDGET_S` reads.
- Changed cases:
  - `QS` now prints instead of running `python`.
  - A commit before a push to another remote is refused.
  - `git status`, `git add` and `git fetch` before a push are refused.
  - The refusal names the first writing step.
- A push of this branch from its own worktree passes the hook.
