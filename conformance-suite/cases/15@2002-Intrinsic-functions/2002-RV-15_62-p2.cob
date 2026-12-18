      *>--- conformance-case
      *> id: 2002-RV-15_62-p2
      *> rules: [2002-RV-15.62-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.62 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A   PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE WS-A = FUNCTION PRESENT-VALUE (0 100) + 1
           DISPLAY WS-A
           COMPUTE WS-A = FUNCTION PI * 100
           DISPLAY WS-A
           COMPUTE WS-A = FUNCTION REM (11 4) * 10 + 1
           DISPLAY WS-A
           COMPUTE WS-A = FUNCTION SIN (0) + 5
           DISPLAY WS-A
           COMPUTE WS-A = FUNCTION NUMVAL ("12") + 1
           DISPLAY WS-A
           IF FUNCTION RANDOM (1) < 1 AND FUNCTION RANDOM >= 0
               DISPLAY "RANDOM OK"
           ELSE
               DISPLAY "RANDOM BAD"
           END-IF
           STOP RUN.
