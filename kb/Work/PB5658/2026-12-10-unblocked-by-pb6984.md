# PB5658: unblocked by the PB6984 determination (2026-12-10, wave 20262446 group B)

PB6984 is decided (`kb/Work/PB6984/2026-12-10-determination.md`): at 2002, 2014 and 2023 a data-name-n admits a subscript unless
its own clause refuses it, so this note's question ("WHICH of them a 2002 rule really lets carry a subscript") has its answer per
clause, with checked citations, in that file's table.

What landed with it (kb/Work PB6993): the per-edition table this note asked for, `SubscriptedClauseOperand`, replaces
`EditionInfo.SubscriptedClauseOperands`; a caller names its row, and `ClauseDataNameSubscripted(dref, face, row, rule)` and
`ScreenDataNameShape(..., row)` read it. ASSIGN USING and RECORD DEPENDING ON are wired (admitted at 2002, 2014 and 2023).

What stays here, each a new row of `SubscriptedClauseOperand` plus its caller's move to `ClauseDataNameSubscripted` and a place
that carries the subscripts:
- admitted at 2002 only: LINAGE data-name-1..4 (§2002:13.16.32.2 SR1), OCCURS DEPENDING ON data-name-1, data and report OCCURS
  (§2002:13.16.36.2 SR2), PADDING CHARACTER (§2002:12.3.4.10.2 SR2), SAME AS (§2002:13.16.47.2 SR1), the SORT table-format key
  data-names (the refuter's amendment: no 2002 rule refuses);
- refused at every edition, which the callers already do: OCCURS KEY, DYNAMIC CAPACITY IN, RENAMES, REDEFINES, the SUM addend, the
  SORT and MERGE file keys (each with its own rule in the determination's table);
- APPLY COMMIT is identifier-1, not a data-name-n, and VALUE OF is 1985's alone; SEND / RECEIVE and the record-key-name were not
  read against the default.
