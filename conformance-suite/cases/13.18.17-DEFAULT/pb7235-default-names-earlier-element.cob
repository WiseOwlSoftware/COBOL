      *>--- conformance-case
      *> id: pb7235-default-names-earlier-element
      *> rules: [GR-14.9.50.4-10, GR-13.18.17.4-1, GR-13.18.17.4-2,
      *>    2014-DOC-A.4.13-2, 2014-GR-13.18.18.3-1,
      *>    2014-GR-13.18.18.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR10: identifier-1 "shall not contain or
      *> overlap any data item specified in a DEFAULT clause ... unless
      *> that DEFAULT clause follows, within the subordinate items of
      *> identifier-1, the description of the data item that the DEFAULT
      *> clause references." Here B's DEFAULT names A and M's names N,
      *> each described before it in REC. §2023:13.18.17.4 GR2: "the
      *> default value used is the value of the data item referenced by
      *> identifier-1", and GR1: once A's own default is established,
      *> "any subsequent reference to that data item during the execution
      *> of the current VALIDATE statement uses the default value rather
      *> than the actual content of the item". The DESTINATION clauses
      *> show each default B and M take (§2023:13.18.18.4).
      *>   A X(3) DEFAULT "DEF"      B X(3) DEFAULT A, DESTINATION OUT-B
      *>   N 99   DEFAULT 42         M 99   DEFAULT N, DESTINATION OUT-M
      *> Expected, case by case:
      *>  1 A "ABC", B spaces: B's default is A's content: ABC.
      *>  2 A spaces, B spaces: A takes "DEF", which B's default reads: DEF.
      *>  3 B "XYZ": no default for B, OUT-B takes its content: XYZ.
      *>  4 N "7x" (invalid on format, so N takes 42), M "zz" (invalid on
      *>    format): M's default reads N's: 42.
      *>  5 N "05", M "zz": N takes no default, so M's reads N's content: 05.
      *>  6 VALIDATE B alone, A spaces: A is no element of the operand, so
      *>    it takes no default and B's default is A's content: spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235DE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A         PIC X(3) DEFAULT "DEF".
           05  B         PIC X(3) DEFAULT A DESTINATION OUT-B.
           05  N         PIC 99 DEFAULT 42.
           05  M         PIC 99 DEFAULT N DESTINATION OUT-M.
       01  OUTS.
           05  OUT-B     PIC X(3).
           05  OUT-M     PIC 99.
       PROCEDURE DIVISION.
           MOVE "ABC   0505" TO REC
           VALIDATE REC
           DISPLAY "1 [" OUT-B "]"
           MOVE "      0505" TO REC
           VALIDATE REC
           DISPLAY "2 [" OUT-B "]"
           MOVE "ABCXYZ0505" TO REC
           VALIDATE REC
           DISPLAY "3 [" OUT-B "]"
           MOVE "ABCXYZ7xzz" TO REC
           VALIDATE REC
           DISPLAY "4 [" OUT-M "]"
           MOVE "ABCXYZ05zz" TO REC
           VALIDATE REC
           DISPLAY "5 [" OUT-M "]"
           MOVE "      0505" TO REC
           VALIDATE B
           DISPLAY "6 [" OUT-B "]"
           STOP RUN.
