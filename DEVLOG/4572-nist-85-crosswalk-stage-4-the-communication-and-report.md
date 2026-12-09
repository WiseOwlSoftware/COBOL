## Entry 4572 — 2026-12-09 06:53 PST — NIST-85 crosswalk Stage 4: the Communication and Report Writer modules' units read through their statements

**What.** kb/Work PB4696's sixth Stage 4 step (wave 20262417, group A). The 84 open units of the Communication programs
(CM101M, CM102M, CM105M, CM202M, CM303M) and the Report Writer programs (RW101A to RW104A, RW302M) are adjudicated to `rows` in
`tests/nist/crosswalk/`; none of these programs sets an ANSI-REFERENCE, so the mechanical map had left 79 of them `unmapped`
and 5 OBSOLETE flags `ambiguous`.

**Re-probe.** On the branch's base (main 38c4ce62a9) `crosswalk.py` read `5632 of 6909 ISO-language units owed (mapped 2329,
ambiguous 2407, unmapped 2166, excluded 199)` and `suite_status.py --edition 85` `NIST 5632`; the CM and RW units were open as the
note said.

**The readings.** A Communication unit maps to the rules its RECEIVE, SEND, ENABLE, DISABLE or ACCEPT MESSAGE COUNT statements
invoke by their phrases, the CD rules of the items its test sets for the statement, and the CD rules of the items it reads back
(the status key with §1985:XIV.2.2.5 and its table, the error key with §1985:XIV.2.2.6 and its table). Its statements are found
before its `PAR-NAME` move or, when CCVS named the test first (CM202M's RECEIVE tests), after it. A CD item described by a record
under the CD is placed by its character positions. A Report Writer unit maps to its INITIATE, GENERATE or TERMINATE rules, the
TYPE, presentation-table, LINE NUMBER and PAGE rules of the groups the report presents, and the LINE-COUNTER or PAGE-COUNTER
rules it reads. A TERMINATE unit inspects the report, so it adds the printed items' COLUMN NUMBER, SOURCE and VALUE rules. Its
region covers CCVS's sub-tests (`MOVE 2 TO REC-CT`). A test with no statement of its own reads the state the previous unit's
statements left. CM303M's two WITH KEY flags take their whole element. RW302M's three flags take their element's chapter VII
rows, since TFIL is sequential.

**Refuters.** For each module, a second extraction that shares no code with the adjudicator: CM 53 checked, 0 refuted; RW 31
checked, 0 refuted. Controls refuted every proposal when its rows were swapped for another's (53/53, 31/31) or lost one row
(53/53, 31/31).

**Result.** `crosswalk.py --build`: `BUILD GREEN: wrote 459 file(s) ... 1472 adjudicated entries kept verbatim, 0 conflict(s)`;
`--check`: `GREEN: 0 problem(s) over 459 programs`. Mapped 2,329 to 2,413, ambiguous 2,407 to 2,402, unmapped 2,166 to 2,087;
`suite_status.py --edition 85` NIST 5,632 to 5,627. A `rows` unit stays owed until a cleared test witnesses each of its rows.

**Docs.** Design §6.3 gains the paragraph "Stage 4, sixth step". The tranche's record is
`kb/Work/PB4696/2026-12-09-communication-report-writer-tranche.md`. It ends with the lead for the 34 OBSOLETE flags still open.
In 14 of them a relative or indexed chapter's row only points at the sequential chapter's clause (§1985:IX.2.8.3 GR1).

**Not landed.** PB4696 stays open (4,489 units: NC 2,400, IX 572, SQ 488, SG 345, DB 219, RL 213, SM 109, IC 92, OB 51; the 16
`nist:` test-refs and the NIST axis). PB4683, PB4685, PB4686, PB4687, PB4689, PB4690, PB4691, PB4692 and PB4697 wait on it through
their `blocked_by` chains and were not started.

