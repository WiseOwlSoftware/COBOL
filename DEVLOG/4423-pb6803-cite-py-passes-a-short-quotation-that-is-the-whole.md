## Entry 4423 — 2026-12-05 10:07 PST — PB6803: cite.py passes a short quotation that is the whole text of the one unit it cites

`cite.py --check` refused every quotation of fewer than four real words (`quote-too-short`, kb/Work PB5317), before
it read the designator. A unit that is itself that short, a two- or three-word table row (`§2002:8.1.2 Table 2 row 2`
"Basic digits | 0, 1, ... 9 | digits") or a one-line rule (`§2023:6.3.4 SR3` "All spaces."), could never be quoted,
and the PB5456 disposition campaign's check reported about 80 findings no record could repair.

`cite.resolve` now defers the floor when the designator names one unit (a rule or sub-item, an item, `p<n>`, a table
row), and a short quotation passes only when it equals that unit's whole normalized text, its printed label optional
(`cite.quoted`). Part of a unit, a whole unit under another unit's designator, and a short quotation against a clause,
a `Format n` or a captioned `Table n` still fail `quote-too-short`; a quotation of four words or more is checked as
before. One mechanism for 1985, 2002, 2014 and 2023; five new self-test cases cover the arms across editions.

