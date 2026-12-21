      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_4-2
      *> rules: [2002-RV-15.51-T1.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 4 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MININT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-I PIC S9(4) VALUE 13.
       01 WS-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION FACTORIAL(FUNCTION MIN(4 3 6)) TO WS-E
           DISPLAY WS-E
           MOVE FUNCTION MOD(FUNCTION MIN(WS-I 17) 5) TO WS-E
           DISPLAY WS-E
           STOP RUN.
