## Entry 4444 — 2026-12-05 23:23 PST — PB6827 filed; the PB6819 1985 re-reads finished (report footing, VALUE descendant site)

kb/Work PB6827 files a defect the PB6819 re-read found. At `--std 85`, the key check of a format 3 indexed file
(`FileModel.SpecifiedMinRecordSize`) measures a smallest record that holds an OCCURS DEPENDING ON table at its maximum.
`FileModel.VaryMin`, however, lets a WRITE send that record at its minimum occurrences. Prime keys collide and a READ answers
the wrong record. Its fix owes re-reads of 1985-SR-IX.2.5.3-5 and 1985-SR-IX.2.7.3-4.

`code_reads.py import --edition 1985 --pin 28058f8bab --replace` records three upheld reads from slice 1985-pb6819-a:
- 1985-GR-XIII.3.10.10-3 (report footing placement), CONFORMS: its read is no longer owed.
- 1985-SR-II.4.2-2 and 1985-GR-VI.5.15.6-4 (group VALUE), CONFORMS: re-recorded with
  `src/WiseOwl.Cobol.Compiler/Binding/Model/DataItem.cs#DescendantsOf` in their code-location. Account 1's review of the
  PB6819 reads (lead R3-1) found that `CheckGroupValueDeclarationsPass` walks the group's items through it, at the pin
  (line 200) and on main.

`code_reads.py --check 1985`: GREEN. Reads owed a re-read went from 3 to 2: the two IX.2 rows, which wait on PB6827.

