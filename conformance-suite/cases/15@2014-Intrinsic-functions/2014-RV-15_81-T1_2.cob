      *>--- conformance-case
      *> id: 2014-RV-15_81-T1_2
      *> rules: [2014-RV-15.81-T1.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.81 Table 1 row 2 (Intrinsic functions). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 I PIC 9 VALUE 3.
       01 N PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION FACTORIAL(FUNCTION SUM(I N))
           DISPLAY R
           STOP RUN.
