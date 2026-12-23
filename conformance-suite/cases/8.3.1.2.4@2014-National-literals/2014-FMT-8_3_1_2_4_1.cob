      *>--- conformance-case
      *> id: 2014-FMT-8_3_1_2_4_1
      *> rules: [2014-FMT-8.3.1.2.4.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.2.4.1 (National literals). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NX0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION LENGTH(N'') TO N.
           DISPLAY "N=" N(1:1).
           MOVE 9 TO N.
           MOVE FUNCTION LENGTH(NX'') TO N.
           DISPLAY "NX=" N(1:1).
           STOP RUN.
