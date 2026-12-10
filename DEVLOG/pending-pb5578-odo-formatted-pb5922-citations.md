## A FORMATted record may hold an OCCURS DEPENDING ON table; the 2002 argument-class refusals get witnesses

**PB5578 (row 2002-GR-13.16.22.3-3 closes; row -2, the record-less FORMAT file, stays open).** Re-probe: a FORMAT file whose
record held an OCCURS DEPENDING ON table was refused COBOL7344. Now the table is planned at its maximum and each step carries a
`RecordGuard` (the occurrence it belongs to); `RecordFormat.ToExternal` skips the steps the count does not reach (§2002:13.16.36.3
GR7), and `Decode` restores only those and truncates the record image to the last active step, so a RECORD ... DEPENDING ON item
receives the true size. A count in the record is read from the image; a count outside it (working-storage) is read by the WRITE
through `RecordPlan.OutsideCount`, and a READ derives it from the external record length. COBOL7344 now names only what has no
layout: dynamic-length items and tables, a count outside the record that is not working-storage, a count of no readable usage,
ODO inside a table, nested ODO. Goldens: two accepted at 2002 (count in the record with a FUNCTION LENGTH size check, count
outside), one refusal (count in LOCAL-STORAGE), one retargeted refusal (dynamic-length item). With the guards ignored the first
golden's records 1 and 2 read wrong. Tests: RecordFormatTests 12/12; conformance filter 16/16; generate.py --check GREEN.

**PB5922 (rows 2002-AR-15.42.2-1 and 2002-AR-15.43.2-1 close).** The fourteen named diagnostics were probed at 2002 and 2014.
COBOL1628, 1655, 1553, 2749, 0891, 1914, 0859 and 0813 already cite their own edition (cite.py checked; a new 2002 witness for
COBOL0813). COBOL2143 at 2014 printed `§2023:13.18.54.4 GR4`; it now prints `§2014:13.18.54.3 GR4`. Three 2002 refusal goldens
(LOG on an alphanumeric; LOCALE-TIME on a numeric and on a 4-character argument) close the two GAP rows. COBOL1560, 1707, 1688,
1627 and the EC-REPORT-INACTIVE run-time text still carry later-edition numbers; the addendum
kb/Work/PB5922/2026-12-10-fourteen-survey.md names the mechanism (a per-edition descriptor title) and the owner notes (PB5581,
PB6488).
