## Entry 4410 — 2026-12-05 05:51 PST — PB6785 landed: before a push, only a location change or a literal print may run

Rule 2c of `forbidden_commands.py` now:
- refuses a push to any repository after any git call or any step on its line other than a location change or a
  literal `echo`, `ls` or `pwd`;
- keys every GitHub-style remote by owner and repository, whatever the host, port or user;
- treats `HOME`, `XDG_CONFIG_HOME`, `USERPROFILE` (also as `+=`) and `--config-env` as redirects;
- caps the watchdog budget at 15 s outside the self-test.

The four bypasses the third PB6780 hunt reproduced, and four more that the branch review found against a first fix that
allowed "read-only" programs and git calls, are self-test cases that fail on the old hook (441/441 on Windows and Linux).

