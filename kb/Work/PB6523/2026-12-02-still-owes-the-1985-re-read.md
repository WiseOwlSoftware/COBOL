# PB6523 — still waits on the 1985 re-read of five rows (wave 20262265 group A)

**Re-probed on main be8b678b3a.** The five stored 1985 reads that name members this change deletes are still in the store,
unchanged: `tests/version-matrix/code-reads-1985/1985-GR-IX.4.9.4-5.json`, `1985-GR-VIII.4.3.4-5.json`,
`1985-GR-VIII.4.6.4-7.json`, `1985-GR-VIII.4.9.4-13.json`, `1985-GR-VIII.4.9.4-6.json`. So do the 2023 and 2002 inventory rows
the 2026-12-01 addendum lists (`GR-14.9.51.4-14`, `2002-GR-14.8.33.3-2`, …).

**Why the PB6614 re-site does not help here.** `code_reads.py resite` keeps a read whose member moved with its TOKENS
unchanged. This change deletes the organization switches (`WriteAnyOrg`, `RewriteAnyOrg`, `RewriteKeyed`, `WriteKeyed`,
`DeleteRecordInStatement`) and puts their arms into connector overrides. Each read's member is gone, and its text is not
found anywhere else. That is a re-read (a reader and a refuter, `code_reads.py import --replace`), which is the 1985
code-read lane's work and needs agents an implementer does not run.

**Still ready.** The patch `E:\COBOL-coord\scratch\w20262246\w20262246d\pb6523-virtual-verbs.patch` and its converter
`convert_calls.py`. A wave that plans this note should pair it with the five re-reads.
