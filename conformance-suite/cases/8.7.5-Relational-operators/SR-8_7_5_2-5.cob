      *>--- conformance-case
      *> id: SR-8_7_5_2-5
      *> rules: [SR-8.7.5.2-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.5.2 SR5 (Relational operators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           IF A < B
              DISPLAY "A<B TRUE"
           ELSE
              DISPLAY "A<B FALSE"
           END-IF
           IF B < A
              DISPLAY "B<A TRUE"
           ELSE
              DISPLAY "B<A FALSE"
           END-IF
           IF A < A
              DISPLAY "A<A TRUE"
           ELSE
              DISPLAY "A<A FALSE"
           END-IF
           IF B IS NOT < A
              DISPLAY "B NOT<A TRUE"
           ELSE
              DISPLAY "B NOT<A FALSE"
           END-IF
           STOP RUN.
