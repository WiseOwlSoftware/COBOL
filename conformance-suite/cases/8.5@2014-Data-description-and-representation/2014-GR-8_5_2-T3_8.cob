      *>--- conformance-case
      *> id: 2014-GR-8_5_2-T3_8
      *> rules: [2014-GR-8.5.2-T3.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.2 Table 3 row 8 (Data description and
      *> representation). A refusal: the rule forbids line 23 of the
      *> program below, and WiseOwl refuses it at 2014 with COBOL1694
      *> there; a compiler that accepts it fails. Placed from written
      *> and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNZ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION FNZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. f1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO FNZ.
       01 DP USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY FP
           STOP RUN.
       END PROGRAM f1.
