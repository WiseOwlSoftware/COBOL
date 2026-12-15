## The crosswalk keeps a unit off a row no CCVS85 unit can observe

After PB7178 ruled `1985-GR-VII.4.7.4-14` implementor-only, `suite_status.py --edition 85` read `awaiting 190`. 189 of those
units (166 SQ, 13 IC, 9 OB, 1 IX) waited only on `1985-GR-VII.4.7.4-15`, WRITE's end of reel/unit (§1985:VII.4.7.4 GR15, a
DOCUMENTED-NON-SUPPORT row). Their ANSI references cite the whole VII.4.7.4 clause, so the mapper gave each every row under it.
The design already said a unit maps to a non-support row only when its test can observe the row, and named READ's
`1985-GR-VII.4.4.4-9`, but nothing enforced it: READ had no unit only because READ units cite narrower rows.

The mechanism is `crosswalk.py` `UNREACHABLE_ROWS`, a table of the non-support rows no unit can observe with the reason of each
(READ GR9 and WRITE GR15: the end of a reel/unit never arises, every file being one host path). `map_unit` drops a row of the
table from a `rows` unit (a unit whose every cited row is in it is `open`), and `--check` refuses a `rows` unit or an adjudicated
site that names one. The 189 adjudicated entries lost the row through a script that rewrote them with the tool's own
`write_file`; a `--build` keeps them verbatim and `--check` is green. Each of the nine non-support rows was read against the
units that would name it: the two reel rows are in the table; the ENTER rows (a unit using ENTER observes the refusal), the
alignment row (no unit's reference reaches it) and `1989-RV-A.2.11.3-1` (IF107A F-WHENCOMP-01 reads the offset range the owner's
determination departs from) are not, so IF107A F-WHENCOMP-01 stays `awaiting`.

Self-test case 29 replays the defect: a unit citing the rules of WRITE maps without GR15, a unit citing only GR9 is `open`, and
the audit refuses an adjudicated unit and site that name a row of the table. With the table entry removed from the mapper the case
goes RED.

`suite_status.py --edition 85`: awaiting 190 to 1; rows 3, NIST 35 and points 326 unchanged.

The design's sentence on that one unit said the determination of kb/Work PB191 departs "at +14:00 and -14:00". The row's range
is 00 through 13 hours ahead and 00 through 12 behind (§1989:A.2.11.3 RV1), so the departure begins past +13 and past −12; the
sentence now says so, and that IF107A's CON-OFFSET (00 through 13 for either sign) fails only at +14:00. An addendum to PB191
records that 2002, 2014 and 2023 keep the same table, and that since 2014 the offset time formats admit offset hours 00 through 23
(§2023:15.3.3.6.2), a rule the decision did not weigh.
