      *>--- conformance-case
      *> id: 2002-SR-8_8_4_2_4-2
      *> rules: [2002-SR-8.8.4.2.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.4 SR2 (Complex conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABBRCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = 1 OR 2 OR 3
               DISPLAY "IN SET"
           ELSE
               DISPLAY "NOT IN SET"
           END-IF
           IF A = 1 OR 3
               DISPLAY "MATCH"
           ELSE
               DISPLAY "NO MATCH"
           END-IF
           IF A > 1 AND < 3
               DISPLAY "RANGE OK"
           ELSE
               DISPLAY "RANGE BAD"
           END-IF
           IF A < 5 AND > 2
               DISPLAY "IN"
           ELSE
               DISPLAY "OUT"
           END-IF
           STOP RUN.
