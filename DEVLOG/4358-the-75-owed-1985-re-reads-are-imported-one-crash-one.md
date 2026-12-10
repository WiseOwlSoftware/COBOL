## Entry 4358 — 2026-12-04 12:42 PST — The 75 owed 1985 re-reads are imported; one crash, one adjudication, two new notes

The 1985 code reads owed 75 re-reads: 73 rows whose cited code had changed text since their pin, and 2 rows PB6497 fixed.
Two Workflow batches read them at pin 3a9a10a454 (wf_d385d642-14b, slices a-e; wf_faec7913-65c, slices f-i), each slice
read by an Opus adjudicator and refuted by an Opus refuter.

- **Imported:** 68 confirmed, 5 contradicted, 2 undecided before adjudication. `code_reads.py --check 1985` moves from
  1341 confirmed · 6 contradicted to 1338 confirmed · 9 contradicted · 0 undecided · 9 stale, GREEN.
- **PB6752 (crash, open):** the 5 contradicted rows (WRITE and REWRITE on sequential, relative and indexed files). At
  `--std 85` a contained program's WRITE or REWRITE of a container's GLOBAL record under a non-GLOBAL FD with FILE STATUS
  exits 70: no Place for the status item. Reproduced at main 60e99a1fc6.
- **PB6753 (adjudication, landed) and D-85-USE-FILE-NAME-SCOPE:** row 1985-GR-VIII.4.8.4-4 was DOUBTFUL on whether a
  containing program's USE GLOBAL ON file-name shuts a contained program's own open-mode USE out of that file. The ISO
  text scopes the file-name precedence to one procedure division (§2023:14.9.49.4 GR5); the row is CONFORMS.
- **PB6754 (misleads diagnosis, open):** row 1985-SR-XIII.3.18.3-1 was DOUBTFUL; SR1 holds, but `SOURCE SC OF R2` beside
  a same-named counter in R1 draws COBOL2145 with a false reason. The row is adjudicated CONFORMS, naming the note.
- **PB6755 (analysis, open):** a MERGE GIVING whose implicit WRITE fails with status 21 leaves the GIVING file open; the
  question is whether §1985:XI.4.1.4 GR11c's implicit CLOSE still applies.

