      *>--- conformance-case
      *> id: SR-8_7_5_2-3
      *> rules: [SR-8.7.5.2-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.5.2 SR3 (Relational operators). An output test: the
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
       PROCEDURE DIVISION.
           IF A > B
               DISPLAY "GT1"
           ELSE
               DISPLAY "NOT1"
           END-IF
           IF B > A
               DISPLAY "GT2"
           ELSE
               DISPLAY "NOT2"
           END-IF
           IF A > 5
               DISPLAY "GT3"
           ELSE
               DISPLAY "NOT3"
           END-IF
           IF A IS GREATER THAN B
               DISPLAY "GT4"
           ELSE
               DISPLAY "NOT4"
           END-IF
           STOP RUN.
