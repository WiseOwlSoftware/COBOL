      *>--- conformance-case
      *> id: GR-9_4-p1
      *> rules: [GR-9.4-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.4 (I-O, objects, and user-defined functions). A
      *> refusal: the rule forbids line 23 of the program below, and
      *> WiseOwl refuses it at 2023 with COBOL2363 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2023 new-07 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FIRSTV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING P RETURNING R.
           MOVE P TO R.
           GOBACK.
       END FUNCTION FIRSTV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FIRSTV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9 OCCURS 3 VALUE 4.
       01 A PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION FIRSTV(T (ALL)) TO A.
           STOP RUN.
       END PROGRAM MAINP.
