      *>--- conformance-case
      *> id: SR-14_8_3_3-p2-3
      *> rules: [SR-14.8.3.3-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.3 (Returning items). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2023
      *> with COBOL1736 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           CALL "RETDYNS" AS NESTED RETURNING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETDYNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           GOBACK.
       END PROGRAM RETDYNS.
       END PROGRAM RETDYN.
