      *>--- conformance-case
      *> id: SR-8_7_5_2-6
      *> rules: [SR-8.7.5.2-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.5.2 SR6 (Relational operators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       01 C PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           IF A NOT < B
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF
           IF B NOT < A
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF
           IF A NOT < C
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF
           IF B NOT LESS THAN A
               DISPLAY "T4"
           ELSE
               DISPLAY "F4"
           END-IF
           STOP RUN.
