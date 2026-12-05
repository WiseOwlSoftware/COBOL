## PB6780 landed: the licence-stamp push guard fails closed when git is slow

The push rules of `forbidden_commands.py` read git with a 10 s limit per read and took a timeout as "not this
repository", so a push from a clone outside `E:\COBOL` passed unscanned under load. Now one budget (20 s, inside the
hook's 30 s) and a watchdog refuse a push whose git does not answer. `git_pre_push.py` raises `GitDidNotAnswer` instead of
reading a timeout as "no commit" or "no tag". The self-tests no longer depend on host load.
