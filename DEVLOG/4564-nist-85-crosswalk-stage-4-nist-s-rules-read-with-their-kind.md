## Entry 4564 — 2026-12-09 02:51 PST — NIST-85 crosswalk, Stage 4: NIST's rules read with their kind, and 332 units whose words name what NIST cites adjudicated

kb/Work PB4696 (S17), wave 20262413 group A. The group's other notes (PB4683, PB4685, PB4686, PB4687, PB4689, PB4690, PB4691,
PB4692, PB4697) all wait on PB4696 by their `blocked_by` chains and were not started. The group's named root,
`tests/nist/crosswalk/NC401M.json`, is a FIPS program whose every unit is `excluded`; it needed nothing.

Re-probe on this tree (main 3efa9321dc): `python conformance-suite/harness/crosswalk.py` read `5852 of 6931 ISO-language units owed
(... mapped 1604, ambiguous 2888, unmapped 2432 ...)`; `suite_status.py --edition 85` read `NIST 5852`.

**Mechanism 1, the reference reader.** Measuring the 436 open units whose words name the cited held section showed the reader
dropping what NIST wrote: `SR n` was no token (so `5.10.3 SR6` resolved to the whole SR subsection), a list kept its first member
(`GR1,2` mapped GR1), and a general rule typed on the format subsection (`6.16.2 GR2`, `6.20.2 GR10`, `4.7.2 (GR7)`) was looked
for among the format's rows. A rule token now carries its kind and its whole list (`rule_numbers`: `,`, `&`, a range, a lettered
sub-rule), `rule_rows` looks a kinded rule up in the statement's subsection of its kind when the cited one holds none, and
`by_name` reads it the same way. Checked against the folios: INITIALIZE GR2 VI-92, GR5 VI-93, PERFORM GR10 VI-112, START GR7
VIII-34, each the page NIST names or the one after. `--build` (743 adjudications kept, 0 conflicts): 102 units open to rows,
6 SUBTRACT units gain their cited GR2; mapped 1,604 to 1,706; NIST term 5,852 to 5,752.

**Mechanism 2, adjudication.** The 334 remaining words-agree units name a section with no single rule, or a page. Each is
adjudicated to every row its reference names, a page widened to the whole section the words name (a page is no rule boundary),
only when its own test applies the statement: the unit's window runs from the other units' last PAR-NAME move before its own to
their first after it (CCVS moves PAR-NAME before a check in NC109M and after it in NC253A), and a sub-unit checking a further
result of one statement reads its test group. A clause unit needs the program to declare the clause. 332 adjudicated; NC108M's
two `5.3` units stay open. Refuter: a second extraction sharing no code (own move reader, own windows, the verb outside literals,
a clause carried by a data-name the window names or a group holding one, every row's folio or section named by the reference):
332 checked, 0 refuted. It first refuted 5 NC247A units whose window INSPECTs ODO-GRP-00009, the group holding the OCCURS
DEPENDING table; the clause governs that group's size, so the check was widened to groups holding a carrier. Control: every
proposal's rows swapped for another subject's, 332 of 332 refuted. Mapped 1,706 to 2,038, open units 5,218 to 4,886, NIST term
5,752 to 5,734 (a `rows` unit stays owed until each of its rows is witnessed).

Self-review: architecture (the reader stays one mechanism; `by_name` now calls `rule_rows` instead of a second rule filter);
full code (a kinded rule whose statement lacks it stays inexact, case 06c; a paragraph row is never a numbered rule);
duplication (the second rule filter in `by_name` removed). The design's section 6.3 carries the third and fourth steps.

Verdicts: self-test `test_crosswalk.py` 24 cases, 105 expectations PASS; `crosswalk.py --check`
`=== CROSSWALK 85: GREEN: 0 problem(s) over 459 programs ===`; `--build` 1,075 adjudicated entries kept, 0 conflicts.

