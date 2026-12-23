      *>--- conformance-case
      *> id: 2002-RV-15_63-T1_2-2
      *> rules: [2002-RV-15.63-T1.2, 2014-RV-15.6-T22.65,
      *>    2014-RV-15.71-T1.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.63 Table 1 row 2 (Intrinsic functions). A refusal: the
      *> rule forbids line 9 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       01 WS-I PIC 9 VALUE 3.
       01 WS-N PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION RANGE (WS-I WS-N))
           STOP RUN.
