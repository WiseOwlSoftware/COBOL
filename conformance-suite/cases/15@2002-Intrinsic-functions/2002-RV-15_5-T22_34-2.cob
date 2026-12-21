      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_34-2
      *> rules: [2002-RV-15.5-T22.34]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 34 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENDRAFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B12 PIC 1(12) USAGE BIT.
       01 N4  PIC N(4).
       01 R   PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(B12) TO R
           DISPLAY "BOOL=" R
           MOVE FUNCTION LENGTH(N4) TO R
           DISPLAY "NAT=" R
           STOP RUN.
