# The CITATIONS audit's debt baseline

DEBT (kb/Work PB5317, PB4976): every citation the one checker (`scripts/spec/cite.py resolve`) refuses, or whose
designator is in no form the parser reads (designator-not-canonical), that the repository held when its arm landed.
One file per source file, `<the source's repository path>.json`, lists that source's entries by line, citation,
failure kind and reason (kb/Work PB7083: no count beside the entries). The CITATIONS audit allows exactly these and
the baseline may only SHRINK: a new failure is RED, and so is an entry that no longer fails. Repair a citation, then
rewrite the baseline with `python scripts/spec/audit_code_citations.py --write-baseline` (it refuses to add an
entry); `scripts/settle.py` runs that rewrite after every clean merge.
