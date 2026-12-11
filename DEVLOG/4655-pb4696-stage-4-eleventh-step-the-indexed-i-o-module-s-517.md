## Entry 4655 — 2026-12-11 00:03 PST — PB4696 Stage 4, eleventh step: the Indexed I-O module's 517 open crosswalk units adjudicated to rows

The NIST-85 crosswalk's IX programs (IX101A to IX401M) had 517 open units. All are adjudicated to `rows`, none excluded. `crosswalk.py` before:
mapped 3,039, ambiguous 2,210, unmapped 1,414, excluded 233, the NIST term 5,358 of 6,669; after: mapped 3,556, ambiguous 2,205, unmapped 902,
excluded 233, 5,357 of 6,669. `--check` GREEN; `--build` keeps 2,683 adjudicated entries verbatim, 0 conflicts.

The brief calls the module chapter VIII; the indexed module is §1985:IX (VIII is relative), so the rows are IX's. The reading is the Sequential tranche's with each file taking its own
module's chapter (IX106A mixes a relative, an indexed and a sequential file), a test key that carries the file token (F1/F2), and CCVS's own files (the report file and RAW-DATA, the X-card
file) left out of every region. Rows: each statement's format and general rules, INVALID KEY (§1985:IX.1.3.5), AT END (§1985:IX.1.3.6), a variable RECORD clause
(§1985:VII.3.8.4), the ALTERNATE RECORD KEY clause (§1985:IX.2.5), the I-O status (§1985:IX.1.3.4) and USE procedures (§1985:IX.4.8). IX302M's four OBSOLETE flags take chapter IX
candidates and the chapter VII rows chapter IX defers to. An independent refuter (no shared code): 517 checked, 0 refuted; the swap, drop and flip controls each refuted 517 of 517.
Self-review: the nine units whose golden never reports them all check something, so none is `ccvs-scaffolding`. Design §6.3 carries the step; the tranche note is kb/Work/PB4696/2026-12-11-ix-tranche.md.

Review round 1: IX106A's REWRITE-TEST-GF-01 lacked the REWRITE it names (its region began after the statement); it now carries the relative READ, indexed READ and
relative REWRITE rows, and IX106A's bases name each unit's own modules. `crosswalk.py --check` gained the audit that caught it: a `rows` unit whose PAR-NAME move sits in a file
statement's INVALID KEY or AT END phrase must hold a row of that statement (GREEN over all 459 programs; RED on the pre-fix file).

