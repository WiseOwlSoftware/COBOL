      *>--- conformance-case
      *> id: 2002-SR-10_1-p3
      *> rules: [2002-SR-10.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.1 p3 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "INNER1"
           CALL "INNER2"
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1.
       PROCEDURE DIVISION.
           DISPLAY "INNER1 RUN"
           EXIT PROGRAM.
       END PROGRAM INNER1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER2.
       PROCEDURE DIVISION.
           DISPLAY "INNER2 RUN"
           EXIT PROGRAM.
       END PROGRAM INNER2.
       END PROGRAM OUTER.
