      *>--- conformance-case
      *> id: 2002-RV-15_29-p1
      *> rules: [2002-RV-15.29-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.29 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEST.
       PROCEDURE DIVISION.
           IF FUNCTION EXP(1) > 2.718 AND FUNCTION EXP(1) < 2.719
               DISPLAY "EXP1 OK"
           ELSE
               DISPLAY "EXP1 BAD"
           END-IF
           IF FUNCTION EXP(2) > 7.389 AND FUNCTION EXP(2) < 7.390
               DISPLAY "EXP2 OK"
           ELSE
               DISPLAY "EXP2 BAD"
           END-IF
           IF FUNCTION EXP(0) > 0.999 AND FUNCTION EXP(0) < 1.001
               DISPLAY "EXP0 OK"
           ELSE
               DISPLAY "EXP0 BAD"
           END-IF
           STOP RUN.
