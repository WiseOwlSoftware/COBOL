      *>--- conformance-case
      *> id: 2002-RV-15_31-p2
      *> rules: [2002-RV-15.31-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.31 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-N   PIC 9(4) VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-STR(FUNCTION FACTORIAL(0):FUNCTION FACTORIAL(3))
           COMPUTE WS-N = FUNCTION FACTORIAL(4) + 1
           DISPLAY WS-N
           STOP RUN.
