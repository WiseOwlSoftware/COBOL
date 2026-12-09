## Entry 4401 — 2026-12-05 03:04 PST — PB6785 filed: four ways past the push guard's destination model

The third round of the PB6780 fail-open hunt reproduced four ways to push a stamped commit to this repository past
`forbidden_commands.py` rule 2c, all present before PB6780: a remote rewrite earlier on the same line, another spelling
of the GitHub URL, a `HOME` redirect, and `--config-env`. Filed with the fix: judge the destination after the line's
writers, by owner and repository on any GitHub spelling.

