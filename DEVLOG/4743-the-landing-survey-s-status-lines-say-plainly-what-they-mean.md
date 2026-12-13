## Entry 4743 — 2026-12-13 01:32 PST — The landing survey's status lines say plainly what they mean

The branch survey (`scripts/prune_worktrees.py`) and the account-owner check (`scripts/orchestrator/owner.py`) wrote
several status lines in a dense, hard-to-read way. They now say it simply, and no behaviour changed.

- "account lane `X` owns it (its report's account field (...)), and this is `Y`'s: that account runs it start to finish"
  is now "the `X` account runs it, not this `Y` account (...; kb/Work PB6759)".
- "its owner cannot be read (...): no lane of either account acts on it, never a default to this one" is now
  "its owner cannot be read (...), so no lane of either account acts on it".
- "touched N min ago (under --min-age M)" is now "changed N min ago, too recent to judge with --min-age M".
- "replayed by X (IN FLIGHT): every commit of it is on that branch, patch-equivalent or identical, so its work lands
  through it and the planner plans no finisher of its own" is now "every commit is also on that branch, which lands them".
- "contained in X (S): its work lands through that branch" is now "contained in X (S), which lands it".
- "N file(s)", "commit(s)", "path(s)", "finding(s)" and "ref(s)" read as one or many by the count.
- Operator-hold and live-agent lock text no longer nests parentheses: "set 8 days ago, re-ask 2026-12-10: reason" and
  "a live agent, claude agent wf_.. (pid N)".

The self-tests that assert these lines were updated with them.

