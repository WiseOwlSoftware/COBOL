- **D-85-EXTERNAL-FD-AGREEMENT — the agreement of file description entries for one external file connector across
  separately compiled programs at COBOL-85.** This entry speaks for COBOL-85. The 1985 general rules that
  tie the descriptions of one external file connector together state what the run unit must have, for instance "all file
  description entries in the run unit which are associated with this file connector must have" a LINAGE clause and its values
  in common (`§1985:VII.3.7.4 GR11`), and none states a consequence; `§1985:I.1.6` gives the result of a violation: "The
  results of violating the formats or rules of Standard COBOL are undefined unless otherwise specified in this standard".
  Wise Owl COBOL checks these rules where both descriptions are in one compilation group (COBOL6847), and the same for the
  descriptions of one external record, which "must define the same number of standard data format characters"
  (`§1985:X.4.5.4 GR2`; COBOL7735). It does not compare the descriptions
  of two separately compiled programs at `--std 85`, at compile time or at run time; a run unit that violates them has
  undefined results, as the text says. Each declaring program's own description must still name external data items where
  the text requires one (the LINAGE data-names; the PADDING CHARACTER data item, `§1985:VII.2.7.4 GR6`).
  An undefined result is not a crash. Take two separately compiled programs at
  `--std 85`, the first describing an EXTERNAL record and an EXTERNAL file's record at 10 characters, the second describing
  both at 100, the second writing all 100. The run ends normally. The shared external record keeps the first
  description's 10 characters: the second program's positions 11 to 100 read as spaces, and its stores there do not reach
  the record. The file's record is likewise written and read at 10 characters. There is no out-of-range access and no exception.
  That the descriptions of separately compiled programs are not compared is a documented limit of Wise Owl COBOL.
