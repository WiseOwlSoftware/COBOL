      *>--- conformance-case
      *> id: pb7913-variable-elements-do-not-match-relation-ok
      *> rules: [GR-8.5.1.12.1-2, SR-8.5.1.12.1-p2, GR-8.5.1.12.3-p2,
      *>    2014-GR-8.5.1.9-2, 2014-GR-8.5.1.9-p2,
      *>    2014-GR-8.5.1.9.2-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> The control of pb7913-variable-elements-do-not-match-relation:
      *> the elements of the two tables are of one length, so the groups
      *> are compatible. G2 has the content of G1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913EC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 T1 OCCURS 2.
             10 F1 PIC XX.
             10 D1 PIC X DYNAMIC LENGTH.
       01 G2.
          05 T2 OCCURS DYNAMIC CAPACITY IN C2.
             10 F2 PIC XX.
             10 D2 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           MOVE "ab" TO F1 (1) F1 (2)
           MOVE "x" TO D1 (1) D1 (2)
           MOVE G1 TO G2
           IF G1 = G2 DISPLAY "EQUAL"
           ELSE DISPLAY "UNEQUAL" END-IF
           STOP RUN.
