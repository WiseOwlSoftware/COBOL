      *>--- conformance-case
      *> id: 2014-GR-8_3_1_2_3_3-4
      *> rules: [2014-GR-8.3.1.2.3.3-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.2.3.3 GR4 (Boolean literals). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6ZLB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(3).
       01 LE PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH(B"") TO L
           MOVE L TO LE
           DISPLAY "Q " LE
           MOVE FUNCTION LENGTH(B'') TO L
           MOVE L TO LE
           DISPLAY "A " LE
           MOVE FUNCTION LENGTH(B"0") TO L
           MOVE L TO LE
           DISPLAY "1 " LE
           STOP RUN.
