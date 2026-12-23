      *>--- conformance-case
      *> id: 2014-SR-14_8_1_1-p2
      *> rules: [2014-SR-14.8.1.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.1.1 p2 (Parameters). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1688 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r34 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG GLOBAL.
          05 PX PIC X(3).
       01 A TYPE T.
       PROCEDURE DIVISION.
           CALL "S" AS NESTED USING A
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F.
          05 PX PIC X(3).
       PROCEDURE DIVISION USING F.
           GOBACK.
       END PROGRAM S.
       END PROGRAM MAINP.
