- **D-READ-RELATIVE-KEY-SIZE-STATUS — a relative record number too large for the RELATIVE KEY item gives the I-O status 14.**
  A sequential READ of a relative file that finds a record whose number has more digits than the RELATIVE KEY item sets the
  status to 14, and the at end condition exists (§2023:14.9.30.4). The rule for the at end condition then starts by setting
  the status to 10 (§2023:14.9.30.4 GR24 a)). Wise Owl COBOL keeps 14: the AT END phrase is executed, the program can tell a
  key item that is too small from the end of the file, and the next sequential READ has the status 46. The I-O status 14 has a
  definition of its own (§2023:9.1.13.4), which no READ could give if 10 replaced it. COBOL-2002 and COBOL-2014 are treated in
  the same way.
  <!-- maintainers: Pinned by
  `conformance:cases/9.1.13.4-At-end-condition-with-unsuccessful-completion/relative_key_too_small_read_previous_14`. -->
