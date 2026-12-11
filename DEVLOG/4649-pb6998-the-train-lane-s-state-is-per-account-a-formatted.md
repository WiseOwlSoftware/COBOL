## Entry 4649 — 2026-12-10 20:06 PST — PB6998: the train lane's state is per account; A FORMATted record may hold an OCCURS DEPENDING ON table; the 2002 argument-class refusals get witnesses

### PB6998: the train lane's state is per account

A train carries only its own account's branches, and its bisection reads that account's READY list, but its cycle, hold and history were one shared state that both accounts' landing drivers stepped. On 2026-12-10 account 2's driver stepped account 1's RED train 20261210T172947Z: its bisection read the members as no longer READY and ended naming nobody, so the same failing tip rode train 20261210T185227Z and spent a second whole-population gate.

`train_lane.lane_dir(cdir, account)` is now `<coord>/train-lane/<account lane>/`; `Effects.account` carries the stepping account (`owner.mine`, the same reading as the READY filter), and every state read and write goes through it; the landing driver's path list reads its own account's cycle. The self-test `case_059` steps the other account's driver over a RED train and finds it changes nothing, then the owner's driver bisects it to its red member.

At landing the live shared state (`<coord>/train-lane/cycle.json`, `hold.json`, `history.jsonl`) moves by hand into the directory of the account that owns the train in flight.

### A FORMATted record may hold an OCCURS DEPENDING ON table; the 2002 argument-class refusals get witnesses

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

