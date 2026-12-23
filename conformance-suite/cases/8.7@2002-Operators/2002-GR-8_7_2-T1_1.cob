      *>--- conformance-case
      *> id: 2002-GR-8_7_2-T1_1
      *> rules: [2002-GR-8.7.2-T1.1, 2014-GR-8.7.2-T1.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.2 Table 1 row 1 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BANDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R-X PIC X(4).
       01 B1 PIC 1(4) USAGE DISPLAY VALUE B"1100".
       01 B2 PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01 R  PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           COMPUTE R = B1 B-AND B2
           MOVE R TO R-X
           DISPLAY R-X
           STOP RUN.
