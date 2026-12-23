      *>--- conformance-case
      *> id: 2014-RV-15_6-T22_74
      *> rules: [2014-RV-15.6-T22.74]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 74 (Intrinsic functions). A refusal:
      *> the rule forbids line 13 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1627 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r34 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       01 N-E PIC ZZZ9.
       01 R PIC 9V9(5).
       01 R-E PIC 9.9(5).
       01 X PIC X(12).
       01 V PIC 9(4)V9 VALUE 1995.5.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION FACTORIAL (
               FUNCTION STANDARD-DEVIATION (1 3))
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
