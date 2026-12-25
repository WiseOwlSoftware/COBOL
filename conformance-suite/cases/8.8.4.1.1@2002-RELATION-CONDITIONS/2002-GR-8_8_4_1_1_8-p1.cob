      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_8-p1
      *> rules: [2002-GR-8.8.4.1.1.8-p1, 2014-GR-8.8.4.1.1.8-p1, 2002-GR-8.8.4.1.1.8.1-1, 2014-GR-8.8.4.1.1.8.1-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.8 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 N2 PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 N3 PIC N(3) USAGE NATIONAL VALUE N"ABD".
       PROCEDURE DIVISION.
           IF N1 = N2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF N1 = N3
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
