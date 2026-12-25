      *>--- conformance-case
      *> id: 1985-GR-VI_5_3_4-1-justified-85
      *> rules: [1985-GR-VI.5.3.4-1]
      *> flag: {kind: syntax, at: [85], why: "that the item is a group
      *>    is read in the entries that follow"}
      *> control: 1985-GR-VI_5_3_4-1-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.3.4 GR1: "The clauses SYNCHRONIZED, PICTURE,
      *> JUSTIFIED, and BLANK WHEN ZERO must not be specified except for
      *> an elementary data item." The marked entry of the group G-J has
      *> the clause JUSTIFIED RIGHT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1ELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-P.
           05  P1 PIC X(2) VALUE "PI".
       01  G-S.
           05  S1 PIC 9(4) COMP SYNCHRONIZED VALUE 12.
<<     01  G-J JUSTIFIED RIGHT.
           05  J1 PIC X(4) JUSTIFIED RIGHT.
       01  G-B.
           05  Z1 PIC 9(2) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" P1 "]".
           IF S1 = 12 DISPLAY "12" ELSE DISPLAY "NOT 12".
           MOVE "AB" TO J1.
           DISPLAY "[" J1 "]".
           MOVE 0 TO Z1.
           DISPLAY "[" Z1 "]".
           STOP RUN.
