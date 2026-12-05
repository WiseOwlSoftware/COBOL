# PB6602: the same misread on the LIVE arm, under load (2026-12-05, account 1)

This file stands beside the note (CLAUDE.md rule 8).

**Seen.** Gate run 000002-20261205T091830Z of branch `pb5977-semgrep-timeout-not-unreadable` (host at 100 % CPU, about 40
python processes from other gates; log `E:\COBOL-coord\scratch\acct1-85a\gate-pb5977-2.log:1445`):
`filter_population.py --self-test: RED (exit 1) in 1879.5s`. The FIRST case, `a live term is silent`
(`FullyQualifiedName~AbbreviatedConditionDifferentialTests`), got `DEAD FILTER TERM ... selects no test in
WiseOwl.Cobol.Tests.Conformance`. The next seven cases use the same term, and every one judged it live (PASS). So one discovery
of the filtered assembly listed nothing under load, and the term was reported DEAD instead of `SELF-TEST CANNOT RUN`.

**For the fix.** This is the note's `listed_names` sibling question, answered: an empty discovery is misread on the filtered
side too, and not only when it lists no test at all. The fix's guard must cover every discovery the self-test reads (an empty
or failed listing is exit 2, naming the project), and the gate's own DEAD check (`filter_population.py` outside the
self-test) needs the same guard. A dead verdict that is really a timed-out listing would stop a real gate as well.
