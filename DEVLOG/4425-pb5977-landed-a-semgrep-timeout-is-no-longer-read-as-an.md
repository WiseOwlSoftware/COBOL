## Entry 4425 — 2026-12-05 10:41 PST — PB5977 landed: a semgrep timeout is no longer read as an unreadable file

`scripts/semgrep/verify.py` CHECK 2 failed on a different set of "unreadable" product files each run and passed on a rerun.
The cause was semgrep's default 5 s per-file timeout under gate load: `unreadable_files` counted a `Timeout` entry as a
whole-file parse failure, and `scripts/arch/r2_inputs.py` used the same list to excuse a timed-out file's rules from an R2
review. Every scan now runs with `--timeout 0`, only a parse failure makes a file unreadable, and any other unfinished
forced parse stops loudly. Filed PB6777: no gate runs `verify.py`.

Filed PB6780 from this branch's gate: the licence-stamp push guard fails open when git takes more than 10 s, so
`test_forbidden_commands.py` read 397/400 under gate load and 400/400 alone.

