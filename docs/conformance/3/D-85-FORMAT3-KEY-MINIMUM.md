- **D-85-FORMAT3-KEY-MINIMUM — at COBOL-85 a format 3 RECORD clause's "minimum record size specified for the file" is the
  smaller of integer-4 and the smallest record described.** This entry speaks for COBOL-85, rows
  `1985-SR-IX.2.7.3-4` (the prime key), `1985-SR-IX.2.5.3-5` (an alternate key) and `1985-SR-XI.4.4.3-4` (a sort key). A key "must be contained within the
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

  **A WRITE, REWRITE or RELEASE of a record shorter than x sends x characters.** `§1985:VII.3.8.4 GR15` counts an OCCURS
  DEPENDING ON table at its maximum, so x can be larger than the record at its present count. Example: RECORD CONTAINS 57
  TO 60 over a record of 7 characters and a table of 1 to 10 elements of 5; at a count of 1 the record has 12 characters,
  and a key at 20 to 24 is legal. The 1985 text makes the elements above the count undefined (`§1985:VI.5.8.4 GR2b`) and
  does not say what the file receives in their place. This compiler sends the record at x characters, the characters past
  the record being the content of the record area (the rule of D-WRT1). Every key that the key rules admit is then in the
  record with the value that the program stored; cut short, two records with different keys had the same key of spaces.
  The rule holds for an indexed file and a sort-merge file with a format 3 RECORD clause at COBOL-85. No portable program
  can rely on it, so its tests are WiseOwl COBOL's own: `pb6827_prime_key_past_odo_record_minimum_written_at_x`,
  `pb6827_alternate_key_past_odo_record_minimum_written_at_x` and `pb6827_sort_release_odo_record_key_past_minimum`.

  GnuCOBOL decides the same way (CLAUDE.md rule 1: the text leaves the choice, and GnuCOBOL decides). `cobc -std=cobol85`
  (GnuCOBOL 3.2.0) refuses both programs that one reading admits:
  - `k5-f3-under.cob` (10 TO 50 over one 50-character record, key at 11..15): "minimal record length 10 can not hold the
    key item 'FK'";
  - `k5-f3-small-prime-out.cob` (30 TO 50 over records of 50 and 10): "size of record 'FS' (10) smaller than minimum of
    file 'F' (30)".

  Both probes are in `E:/COBOL-coord/scratch/reread-1985-pb6827/gc/`. The refuter that raised the question is in
  `E:/COBOL-coord/scratch/reread-1985-pb6827/out/1985-pb6827-a-refute.json`.
