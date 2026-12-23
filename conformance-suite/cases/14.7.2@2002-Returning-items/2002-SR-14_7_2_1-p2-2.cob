      *>--- conformance-case
      *> id: 2002-SR-14_7_2_1-p2-2
      *> rules: [2002-SR-14.7.2.1-p2, 2014-SR-14.8.2.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.1 p2 (Returning items). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1736 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-A TYPEDEF STRONG GLOBAL.
          05 PX PIC X(3).
       01 T-B TYPEDEF STRONG GLOBAL.
          05 PX PIC X(3).
       01 W TYPE T-B.
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED RETURNING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R TYPE T-A.
       PROCEDURE DIVISION RETURNING R.
           MOVE "ABC" TO PX OF R
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM OUTERP.
