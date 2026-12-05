## PB6785 landed: the push guard judges a push only after the steps before it can change nothing

Rule 2c of `forbidden_commands.py` now:
- refuses a push to any repository that follows a step that could write, such as a commit, a remote or configuration
  rewrite, a script, or a redirect to a file;
- keys every GitHub-style remote by owner and repository, whatever the host, port or user;
- treats `HOME`, `XDG_CONFIG_HOME`, `USERPROFILE` and `--config-env` as redirects;
- caps the watchdog budget at 15 s outside the self-test.

The four bypasses the third PB6780 hunt reproduced are each a self-test case that fails on the old hook (432/432 on
Windows and Linux).
