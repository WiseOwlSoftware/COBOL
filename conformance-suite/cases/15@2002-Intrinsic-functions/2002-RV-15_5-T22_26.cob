      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_26
      *> rules: [2002-RV-15.5-T22.26]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 26 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FACTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N      PIC 9(2) VALUE 5.
       01  WS-RESULT PIC 9(6).
       01  WS-RESULT-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-RESULT = FUNCTION FACTORIAL(WS-N)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           COMPUTE WS-RESULT = FUNCTION FACTORIAL(0)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           COMPUTE WS-RESULT = FUNCTION FACTORIAL(1)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE 7 TO WS-N
           COMPUTE WS-RESULT = FUNCTION FACTORIAL(WS-N)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           STOP RUN.
