      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1_3-p2
      *> rules: [2002-GR-8.8.1.3.1.3-p2, 2014-GR-8.8.1.3.1.3.2-p2,
      *>    2014-GR-8.8.1.3.1.3.4-p2]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1.3 p2 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A        PIC 9V9.
       01 B        PIC S9.
       01 C        PIC 9V99.
       01 T        PIC 9V9.
       01 A-ED     PIC 9.9.
       01 B-ED     PIC -9.
       01 C-ED     PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE A ROUNDED = 2 / 8
           MOVE A TO A-ED
           DISPLAY A-ED
           COMPUTE T = 2 / 8
           MOVE T TO A-ED
           DISPLAY A-ED
           COMPUTE B ROUNDED = -5 / 2
           MOVE B TO B-ED
           DISPLAY B-ED
           COMPUTE C ROUNDED = 2 / 3
           MOVE C TO C-ED
           DISPLAY C-ED
           STOP RUN.
