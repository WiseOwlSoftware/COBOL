      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_4-p2
      *> rules: [2002-GR-8.8.4.1.1.4-p2, 2014-GR-8.8.4.1.1.4-p2,
      *>    2002-SR-8.8.4.1.1-6, 2014-SR-8.8.4.1.1-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.4 p2 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "123  ".
       01 WS-B PIC X(5) VALUE "00123".
       PROCEDURE DIVISION.
           IF WS-A = 123
               DISPLAY "A EQUAL"
           ELSE
               DISPLAY "A NOT EQUAL"
           END-IF
           IF WS-B = 123
               DISPLAY "B EQUAL"
           ELSE
               DISPLAY "B NOT EQUAL"
           END-IF
           STOP RUN.
