      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_7-p1
      *> rules: [2002-GR-8.8.4.1.1.7-p1, 2014-GR-8.8.4.1.1.7-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.7 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) USAGE BIT VALUE B"1010".
       01 B2 PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01 B3 PIC 1(4) USAGE DISPLAY VALUE B"1011".
       PROCEDURE DIVISION.
           IF B1 = B2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF B1 = B3
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
