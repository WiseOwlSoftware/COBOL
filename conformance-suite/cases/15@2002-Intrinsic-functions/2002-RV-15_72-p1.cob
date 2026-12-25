      *>--- conformance-case
      *> id: 2002-RV-15_72-p1
      *> rules: [2002-RV-15.72-p1, 2014-RV-15.82.3-1, 2014-RV-15.82-p1,
      *>    2002-RV-15.72.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.72 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TANTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T PIC S9V9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-T = FUNCTION TAN(0.785398163397)
           IF WS-T > 0.9999 AND WS-T < 1.0001
               DISPLAY "TAN PI/4 OK"
           ELSE
               DISPLAY "TAN PI/4 BAD"
           END-IF
           COMPUTE WS-T = FUNCTION TAN(1)
           IF WS-T > 1.5573 AND WS-T < 1.5575
               DISPLAY "TAN 1 OK"
           ELSE
               DISPLAY "TAN 1 BAD"
           END-IF
           COMPUTE WS-T = FUNCTION TAN(-0.5)
           IF WS-T > -0.5465 AND WS-T < -0.5462
               DISPLAY "TAN -0.5 OK"
           ELSE
               DISPLAY "TAN -0.5 BAD"
           END-IF
           STOP RUN.
