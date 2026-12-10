# PB6974: the branch is BLOCKED on three owed 1985 code re-reads (wave 20262435 D, 2026-12-09)

This file stands beside the note (CLAUDE.md rule 8). Kind: analysis.

- **Why the branch did not return READY.** `gate.py --audits-only` at 88832a9a89 is RED on CODE READ LANDING: the stored 1985 code reads
  of rows 1985-GR-X.1.3.6-1, 1985-GR-X.4.5.4-1 and 1985-GR-X.5.3.4-9 name `OoEmitter.cs#EmitExternalBackings`, whose text this conversion
  changed (now `OoEmitter.cs#ExternalBackings`; the conversion oracle proves the IL identical). A changed member is owed a re-read by an
  independent reader and refuter, not a re-site. The eight audits that run after it did not run.
- **To unblock.** A code-read reader and refuter slice at the branch head for the three rows, then
  `code_reads.py import --edition 1985 --replace`, then `gate.py --audits-only` again; the branch then returns READY to the train.
- **Not done this wave** (reasons in the report `w20262435d-PB6969-report.md`): PB6975, PB6977, PB6978 and PB6979 wait on text-only I/O
  store primitives; PB6980 needs a redesign of the unit mechanism; PB6969's amendment R1 needs a decision note first; PB6907 item 1 remains.
