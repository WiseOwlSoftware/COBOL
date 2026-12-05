## Entry 4398 — 2026-12-05 01:56 PST — PB6780 filed: the licence-stamp push guard fails open when git is slow

`forbidden_commands.py` rule 2c allows a push from a clone of this repository outside its own directory when git takes
more than 10 s to answer, contradicting its documented fail-closed rule. Under gate load `test_forbidden_commands.py`
reads 397/400 (400/400 alone). Also a PB6602 addendum: `filter_population.py --self-test` read a live term DEAD under
load.

