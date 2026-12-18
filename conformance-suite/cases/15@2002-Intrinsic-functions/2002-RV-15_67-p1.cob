      *>--- conformance-case
      *> id: 2002-RV-15_67-p1
      *> rules: [2002-RV-15.67-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.67 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SINTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC S9V9(8).
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION SIN(0.5)
           IF WS-R > 0.4794 AND WS-R < 0.4795
               DISPLAY "SIN-HALF OK"
           ELSE
               DISPLAY "SIN-HALF BAD"
           END-IF
           COMPUTE WS-R = FUNCTION SIN(-1)
           IF WS-R > -0.8415 AND WS-R < -0.8414
               DISPLAY "SIN-MINUS-ONE OK"
           ELSE
               DISPLAY "SIN-MINUS-ONE BAD"
           END-IF
           COMPUTE WS-R = FUNCTION SIN(FUNCTION PI / 2)
           IF WS-R > 0.9999
               DISPLAY "SIN-HALF-PI OK"
           ELSE
               DISPLAY "SIN-HALF-PI BAD"
           END-IF
           STOP RUN.
