      *>--- conformance-case
      *> id: 2002-SR-8_7_5_2-5
      *> rules: [2002-SR-8.7.5.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5.2 SR5 (Relational operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           IF A < B
               DISPLAY "A LESS THAN B"
           ELSE
               DISPLAY "A NOT LESS THAN B"
           END-IF
           IF B < A
               DISPLAY "B LESS THAN A"
           ELSE
               DISPLAY "B NOT LESS THAN A"
           END-IF
           IF A < A
               DISPLAY "A LESS THAN A"
           ELSE
               DISPLAY "A NOT LESS THAN A"
           END-IF
           STOP RUN.
