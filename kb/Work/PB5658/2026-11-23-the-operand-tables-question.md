## 2026-11-23 - wave 20262150 group B read the callers' rules; an edition-wide question comes first (PB5658 and PB6038)

Not fixed in this landing; recorded so the next implementer starts here.

**The question.** Each later edition's operand table says a user-defined word operand includes subscripting:
`§2002:5.1.3` "User-defined word, including qualification and subscription if needed", `§2014:5.2.3` the same words, and
`§2023:5.2.4` "User-defined word, including qualification and subscripting if needed" (`cite.py --check` OK for the 2023 one;
`--find` places the 2014 one). kb/Work PB5602's determination (`docs/conformance/3/D-CLAUSE-SUBSCRIPT.md`) reads that table for
2002 only, and `DataBinder.ScreenDataNameShape`'s 2023 arm says a data-name-n "is a qualified-data-name (§2023:8.4.2.2.2 Format 1)
and carries no subscript". A clause that prints no rule of its own against a subscript would then admit one at 2014 and 2023 too.
Settle the edition scope of D-CLAUSE-SUBSCRIPT (a decision note) before any per-clause arm is written.

**The callers' own rules, as read** (each from `cite.py --find`; re-check before quoting):
- OCCURS KEY data-name-2: `§2002:13.16.36.2 SR5` "Data-name-2 shall be specified without the subscripting normally required"
  (refused at 2002); `§2014:13.18.38.2 SR2` "Data-name-1 and data-name-2 shall not be subscripted".
- OCCURS DEPENDING ON data-name-1 (and the report OCCURS): `§2002:13.16.36.2 SR2` "may be qualified" only (admits at 2002);
  `§2014:13.18.38.2 SR2`.
- OCCURS DYNAMIC CAPACITY IN: `§2014:13.18.38.2 SR31` "Data-name-3 shall not be subscripted" (2014 introduces the phrase).
- LINAGE: `§2002:13.16.32.2 SR1` "may be qualified" (admits at 2002); `§2014:13.18.34.2 SR1` "shall not be subscripted".
- RENAMES: `§2014:13.18.45.2 SR7` "Data-name-2 and data-name-3 shall not be subscripted"; the 2002 RENAMES clause is
  `§2002:13.16.43`, its rules not yet read.
- ASSIGN USING: `§2002:12.3.4.2 SR8` "Data-name-1 may be qualified" (admits at 2002); 2014 `§2014:12.4.4.2` prints no subscript
  rule (SR7 only "shall reference an alphanumeric data item").
- PADDING CHARACTER: `§2002:12.3.4.10.2 SR2` "may be qualified" (admits at 2002); not in 2014.
- The PB5602 clauses at 2014: ALTERNATE RECORD KEY `§2014:12.4.4.5.2 SR1`, COLLATING SEQUENCE `§2014:12.4.4.6.2 SR6`, FILE STATUS
  `§2014:12.4.4.7.2 SR1`, RECORD KEY `§2014:12.4.4.11.2 SR1`, RELATIVE KEY `§2014:12.4.4.12.2 SR1`, CONTROL `§2014:13.18.16.2 SR3`.
- Not yet read: RECORD DEPENDING ON (`§2002:13.16.41`), APPLY COMMIT (2002 and 2014 I-O-CONTROL), the SORT and MERGE keys
  (`§2002:14.8.36`, `§2002:14.8.23`, `§2014:14.9.36`), the record-key-name of READ/START, SEND/RECEIVE.

**The cost of an admitting clause.** Admission is not a screen change alone: the clause's consumer must carry the occurrence, as
PB5602 did for FILE STATUS and the keys (`FileModel.*Subscripts`, `FileControlBinder.ScreenClauseOperandOccurrence`,
`PlaceTable.OccurrenceOf`, `ExternalItemIdentity`). ASSIGN USING and PADDING are small (one model field, one resolve screen, one
emitter site each); OCCURS DEPENDING ON with a subscripted object reaches the layout and is the large one.
