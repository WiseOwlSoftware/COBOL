      *>--- conformance-case
      *> id: 2002-GR-10_2-p1
      *> rules: [2002-GR-10.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 p1 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG-A.
       PROCEDURE DIVISION.
           DISPLAY "PROG-A"
           CALL "PROG-B"
           STOP RUN.
       END PROGRAM PROG-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG-B.
       PROCEDURE DIVISION.
           DISPLAY "PROG-B"
           EXIT PROGRAM.
