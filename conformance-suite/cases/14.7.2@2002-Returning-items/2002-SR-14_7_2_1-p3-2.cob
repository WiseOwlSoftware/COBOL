      *>--- conformance-case
      *> id: 2002-SR-14_7_2_1-p3-2
      *> rules: [2002-SR-14.7.2.1-p3, 2014-SR-14.8.2.1-p1,
      *>    2014-SR-14.8.2.1-p4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.1 p3 (Returning items). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1736 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4).
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED RETURNING V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 RN PIC 9.
          05 RT PIC X OCCURS 1 TO 4 TIMES DEPENDING ON RN.
       PROCEDURE DIVISION RETURNING R.
           MOVE 2 TO RN
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
