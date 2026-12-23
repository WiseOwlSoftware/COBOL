      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_1-2
      *> rules: [2002-RV-15.47-T1.1, 2014-RV-15.55-T1.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47 Table 1 row 1 (Intrinsic functions). A refusal: the
      *> rule forbids line 9 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1546 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXT11B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(5) VALUE "apple".
       01 WS-B PIC A(5) VALUE "berry".
       01 WS-X PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(FUNCTION MAX(WS-A WS-B)) TO WS-X
           STOP RUN.
