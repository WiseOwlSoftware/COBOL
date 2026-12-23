      *>--- conformance-case
      *> id: 2014-SR-14_8_2_2-p1
      *> rules: [2014-SR-14.8.2.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.2.2 p1 (Returning items). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1736 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r34 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           CALL "S" AS NESTED RETURNING R
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(8).
       PROCEDURE DIVISION RETURNING X.
           MOVE "A" TO X
           GOBACK.
       END PROGRAM S.
       END PROGRAM MAINP.
