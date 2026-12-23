      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_6-2
      *> rules: [2002-RV-15.51-T1.6, 2014-RV-15.59-T1.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 6 (Intrinsic functions). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINNUMR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-V PIC 9V9 VALUE 3.0.
       01 WS-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION FACTORIAL(FUNCTION MIN(4 WS-V)) TO WS-E
           DISPLAY WS-E
           STOP RUN.
