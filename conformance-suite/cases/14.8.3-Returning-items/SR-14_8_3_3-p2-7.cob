      *>--- conformance-case
      *> id: SR-14_8_3_3-p2-7
      *> rules: [SR-14.8.3.3-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.3 (Returning items). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2023
      *> with COBOL1736 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 999.
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED RETURNING X
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
