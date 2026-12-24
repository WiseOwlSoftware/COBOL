      *>--- conformance-case
      *> id: 2002-RV-15_62-p2
      *> rules: [2002-RV-15.62-p2, 2014-RV-15.69-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.62 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Values hold by the 2002 text (101, 314, 31, 5, 13, RANDOM in
      *> [0,1)), but DISPLAY WS-A shows an unedited numeric item whose
      *> device form is the implementor's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The value of a numeric function is an approximation, so a sum
      *> with one is stored ROUNDED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A   PIC 9(4).
       01  WS-E   PIC Z(3)9.
       PROCEDURE DIVISION.
           COMPUTE WS-A ROUNDED =
               FUNCTION PRESENT-VALUE (0 100) + 1
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A = FUNCTION PI * 100
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A = FUNCTION REM (11 4) * 10 + 1
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A ROUNDED =
               FUNCTION SIN (0) + 5
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A ROUNDED =
               FUNCTION NUMVAL ("12") + 1
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A = FUNCTION RANDOM (1) * 0 + 7
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           IF FUNCTION RANDOM (1) < 1 AND FUNCTION RANDOM >= 0
               DISPLAY "RANDOM OK"
           ELSE
               DISPLAY "RANDOM BAD"
           END-IF
           STOP RUN.
