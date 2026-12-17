      *>--- conformance-case
      *> id: 2002-FMT-8_3_1_2_4_1
      *> rules: [2002-FMT-8.3.1.2.4.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.1 (National literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           MOVE N"ABC" TO W-N
           IF W-N = N'ABC'
               DISPLAY "QUOTE FORMS EQUAL"
           ELSE
               DISPLAY "QUOTE FORMS DIFFER"
           END-IF
           STOP RUN.
