- **D-FIXED-REWRITE-SIZE — the size of the record a sequential REWRITE releases through a record description shorter
  than a Format 1 file's integer-1, per edition** (2026-12-10; kb/Work PB6966, PB1168; rows `1985-GR-VII.3.8.4-3`,
  `GR-14.9.35.4-16`; VCR row 7.142). Every edition states two rules word for word and they do NOT separate the editions:
  the Format 1 rule (§1985:VII.3.8.4 GR3: *"Integer-1 specifies the number of character positions contained in each
  record in the file"*; §2023:13.18.43.4 GR6: *"Integer-1 specifies the number of bytes contained in each record in the
  file"*) and the REWRITE size test (§1985:VII.4.5.4 GR10: *"the number of character positions specified in the record
  referenced by record-name-1"*; §2002:14.8.33.3 GR16 and §2023:14.9.35.4 GR16: *"the record referenced by record-name-1
  is not equal to the number of bytes in the record being replaced"*). Read alone, either pair answers both ways. The
  edition edge is the rule that says what "the record referenced by record-name-1" measures when it is shorter than
  integer-1:
  (i) **COBOL-85: the file's one record size.** §1985:II.2.1.4.1, normative: *"All input-output operations on the file
  can process only this one record size"*, and Format 1 selects it *"regardless of the individual record
  descriptions"*. The 1985 RECORD clause sizes a record by its description only where no RECORD clause is written
  (§1985:VII.3.8.4 GR1: *"If the RECORD clause is not specified, the size of each data record is completely defined in
  the record description entry"*), and its rule that counts *"the number of character positions in the record"* for an
  output statement (§1985:VII.3.8.4 GR10) stands under the Format 2 heading. A file with no RECORD clause is fixed or
  variable as the implementor defines (§1985:II.2.1.4.3); WiseOwl COBOL makes it fixed at its largest record (the
  implicit Format 1, D-FRA), so it is a fixed-length file and §1985:II.2.1.4.1 governs it the same way: its REWRITE
  through a shorter description also releases the file's one size
  (`9.1.13.7-Logic-error-condition-with-unsuccessful-completion/pb1168_rs_rewrite_size_gr16`, `.85.out`). So a REWRITE
  through a 7-position
  description of a `RECORD CONTAINS 10 CHARACTERS` file releases a 10-position record, space-filled as WRITE fills it,
  GR10 of §1985:VII.4.5.4 is met, and the record is replaced with status '00'.
  (ii) **COBOL-2002, 2014 and 2023: the description's own size.** A new rule for ALL FORMATS sizes every record by its
  description (§2002:13.16.41.3 GR3, §2014:13.18.43.3 GR3, §2023:13.18.43.4 GR3: *"The size of a record is determined by
  the sum of the number of bytes in all fixed length elementary items"*), and the 1985 sentence of (i) survives only in
  the informative concepts annex (§2002:E.1.1.4.1, §2014:D.2.1.4.1, §2023:D.2.2.5.1: *"All input-output operations on
  the file may process only this one record size"*), which states no requirement. So the record referenced by
  record-name-1 is the description's 7 bytes, GR16's test fails, and the REWRITE is unsuccessful with '44' and the record
  unchanged (kb/Work PB1168's reading, kept). A record description that is itself integer-1 long, or a variable-length
  description in a fixed file (its size in the fixed form, §2023:13.18.43.4 GR8b), is unaffected in every edition.
  **Mechanism:** `DialectBehavior.FixedFileRewriteCountsFileRecordSize` (2002), asked by `WriteEmitter.RewriteLengthArg`,
  which sends the runtime's fixed record width (-1) at 1985 and the description's size from 2002. Witnesses:
  `VII.3.8@1985-RECORD-CLAUSE/pb6966_rewrite_fixed_file_shorter_description` (85: '00', record replaced) and
  `14.9.35-REWRITE/pb6966_rewrite_fixed_file_shorter_description_2002` (2002, 2014, 2023: '44', record unchanged).
