      *>--- conformance-case
      *> id: 2014-GR-8_3_1_2_3_3-7
      *> rules: [2014-GR-8.3.1.2.3.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.3.3 GR7 (Boolean literals). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BXZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4).
       01 L PIC 9(4).
       01  L-E PIC ZZZ9.
       01  B-E PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(BX"") TO L
           MOVE L TO L-E
           DISPLAY "Q=" L-E
           MOVE FUNCTION LENGTH(BX'') TO L
           MOVE L TO L-E
           DISPLAY "A=" L-E
           MOVE B"1" & BX"" & B"1" TO B
           MOVE B TO B-E
           DISPLAY "CAT=" B-E
           STOP RUN.
