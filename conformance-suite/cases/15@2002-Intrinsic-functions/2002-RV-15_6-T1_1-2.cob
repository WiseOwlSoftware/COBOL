      *>--- conformance-case
      *> id: 2002-RV-15_6-T1_1-2
      *> rules: [2002-RV-15.6-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.6 Table 1 row 1 (Intrinsic functions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I  PIC S9 VALUE -3.
       01 N  PIC 9(4).
       01 N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION FACTORIAL(FUNCTION ABS(I))
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE N = FUNCTION FACTORIAL(FUNCTION ABS(-2))
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
