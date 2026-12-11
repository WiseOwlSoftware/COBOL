## Entry 4681 — 2026-12-11 14:54 PST — PB7016: semgrep 1.189.0's controls and unreadable files

The toolchain bump to semgrep 1.189.0 (PR #2701) left `python scripts/semgrep/verify.py` red, and no gate runs it:
semgrep now reads a C# primary-constructor class header, the construct each of the nine `testdata/unparsed/` controls
used to keep its violation inside an unread span, so all nine read DEAD. Each control's header is now a C# 13 `allows
ref struct` anti-constraint, which this semgrep reports as a PartialParsing span. With the controls passing, check 2
showed the grammar's other move: it gives up on a whole file over a positional var pattern (`x is var (a, b)`, `x is
not var (a, b)`: "Expected explicit type", reproduced in a two-line file), which 11 product files use, and it now reads
the 4 files whose `WHOLE_FILE_UNREADABLE` entries went stale. The table names the 11 and drops the 4, and the comments
name what semgrep 1.189.0 cannot read. The bump unit's step 3 now runs verify.py whenever SEMGREP_VERSION moves.

