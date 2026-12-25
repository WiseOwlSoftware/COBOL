      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_5-p1
      *> rules: [2002-GR-8.8.1.3.5-p1, 2014-GR-8.8.1.3.5-p1,
      *>    2002-GR-8.8.1.3-p1, 2014-GR-8.8.1.3-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.5 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Division: 'exact quotient truncated to 32 significant digits';
      *> but per 8.8.1.3.1.3 rule 3 the 32-digit 1.99...9 from 2/3*3
      *> rounds at 31 digits, so R2 = 2.00, not 1.99; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A        PIC 9 VALUE 2.
       01 B        PIC 9 VALUE 3.
       01 E1       PIC .9(31).
       01 R2       PIC 9V9.
       01 E2       PIC 9.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE E1 ROUNDED = A / B
           DISPLAY E1
           COMPUTE R2 = (A / B - .6666666666666666666666666666666)
               * 10000000000000000 * 10000000000000000
           MOVE R2 TO E2
           DISPLAY E2
           STOP RUN.
