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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> FACTORIAL is integer: WS-STR(1:6) gives ABCDEF and 24 + 1 gives
      *> 25, but the test DISPLAYs the unedited numeric WS-N, which the
      *> suite forbids; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-N   PIC 9(4) VALUE ZERO.
       01 WS-E   PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-STR(FUNCTION FACTORIAL(0):FUNCTION FACTORIAL(3))
           COMPUTE WS-N = FUNCTION FACTORIAL(4) + 1
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           STOP RUN.
