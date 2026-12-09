## Entry 4404 — 2026-12-05 03:52 PST — PB6780 landed: the licence-stamp push guard fails closed when git is slow

The push rules of `forbidden_commands.py` read git with a 10 s limit per read and took a timeout as "not this
repository", so a push from a clone outside `E:\COBOL` passed unscanned under load. Now one budget (15 s, inside the
hook's 30 s) and a watchdog refuse a push whose git does not answer. `git_pre_push.py` raises `GitDidNotAnswer` instead of
reading a timeout as "no commit" or "no tag". The self-tests no longer depend on host load.

A fail-open hunt on the first commit found that a push redirected by `--git-dir` or `GIT_DIR` from another directory
also passed unscanned (an unknown destination was read as "elsewhere"), and that any exception in the push rules
let the push run. Both now refuse.
A second round found that a directory the same line creates (a clone, an init) was judged absent before the line
ran and so pushed unscanned; every unknown destination is now refused.

