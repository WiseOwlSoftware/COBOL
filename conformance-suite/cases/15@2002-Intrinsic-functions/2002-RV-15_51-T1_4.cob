      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_4
      *> rules: [2002-RV-15.51-T1.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 4 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4).
       01 WS-I PIC S9(4) VALUE 3.
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(WS-I 7 5) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION FACTORIAL(FUNCTION MAX(2 3 1)) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION MOD(FUNCTION MAX(WS-I 17) 5) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
