      *>--- conformance-case
      *> id: 2002-RV-15_45-T1_2-2
      *> rules: [2002-RV-15.45-T1.2, 2014-RV-15.53-T1.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.45 Table 1 row 2 (Intrinsic functions). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1546 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCANB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "AbC1D".
       01 X PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(FUNCTION LOWER-CASE(WS-A)) TO X
           STOP RUN.
