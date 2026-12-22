      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_3-2
      *> rules: [2002-SR-14.7.2.2-L3.3, 2014-SR-14.8.2.2-p2,
      *>    2014-SR-14.8.2.2-L3.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SRL3.3 (Returning items). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1736 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES GROUP-USAGE NATIONAL.
          05 RES-A PIC N(2).
          05 RES-B PIC N(4).
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED RETURNING RES
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC N(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE N"ABCDE" TO R
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
