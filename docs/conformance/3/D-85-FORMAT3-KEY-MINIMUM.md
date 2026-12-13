- **D-85-FORMAT3-KEY-MINIMUM — at COBOL-85 a format 3 RECORD clause's "minimum record size specified for the file" is the
  smaller of integer-4 and the smallest record described.** This entry speaks for COBOL-85, rows
  `1985-SR-IX.2.7.3-4` (the prime key), `1985-SR-IX.2.5.3-5` (an alternate key), `1985-SR-XI.4.4.3-4` (a SORT key) and
  `1985-SR-XI.4.1.3-4` (a MERGE key). Sub-rule f of the SORT and MERGE key rules uses the same words, a key within the
  first x positions "where x equals the minimum record size specified for the file" (`§1985:XI.4.4.3 SR4`,
  `§1985:XI.4.1.3 SR4`), and this compiler measures it with the same x (`FileModel.SpecifiedMinRecordSize`). A key "must be contained within the
  first x character positions of the record, where x equals the minimum record size specified for the file"
  (`§1985:IX.2.7.3 SR4`). For format 3 (RECORD CONTAINS integer-4 TO integer-5), integer-4 refers to the smallest record,
  "However, in this case, the size of each data record is completely defined in the record description entry"
  (`§1985:VII.3.8.4 GR14`). The two agree when integer-4 equals the smallest record described. The 1985 text does not say
  which one sets x when a program's integer-4 contradicts its records:
  - read as "specified", x is integer-4;
  - read by GR14's second sentence, x is the smallest record described.

  This compiler takes the smaller of the two, so a key is accepted only when it ends within both, and the WRITE's floor
  (`FileModel.ReleaseFloor`) uses the same x. A program whose key reaches past either reading's x is refused
  with COBOL0863. Neither reading of the text is ever applied to it at run time with a key the record may not hold.

  GnuCOBOL decides the same way (CLAUDE.md rule 1: the text leaves the choice, and GnuCOBOL decides). `cobc -std=cobol85`
  (GnuCOBOL 3.2.0) refuses both programs that one reading admits:
  - `k5-f3-under.cob` (10 TO 50 over one 50-character record, key at 11..15): "minimal record length 10 can not hold the
    key item 'FK'";
  - `k5-f3-small-prime-out.cob` (30 TO 50 over records of 50 and 10): "size of record 'FS' (10) smaller than minimum of
    file 'F' (30)".

  Both probes are in `E:/COBOL-coord/scratch/reread-1985-pb6827/gc/`. The refuter that raised the question is in
  `E:/COBOL-coord/scratch/reread-1985-pb6827/out/1985-pb6827-a-refute.json`.
