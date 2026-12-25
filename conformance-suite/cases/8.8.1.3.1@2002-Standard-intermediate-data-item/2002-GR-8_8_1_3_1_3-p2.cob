      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1_3-p2
      *> rules: [2002-GR-8.8.1.3.1.3-p2, 2014-GR-8.8.1.3.1.3.2-p2,
      *>    2014-GR-8.8.1.3.1.3.4-p2, 2002-GR-8.8.1.3.1.3-3,
      *>    2002-GR-8.8.1.3.1-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1.3 p2 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The fifth line shows that the rounding occurs once, to the
      *> digits of the resultant: .25 - 1E-32 is .24999... with 32
      *> digits, below the tie, so 0.2; rounded to 31 digits first it
      *> would be .25, and then 0.3. In the last line the same value
      *> goes to A with ROUNDED, 0.2, and to D without it: rounded to
      *> 31 digits it is .25 there, and without that rounding 0.24. A
      *> compiler that decides once for the statement gets one wrong.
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
       01 D        PIC 9V99.
       01 T31      PIC V9(31)
                   VALUE .0000000000000000000000000000001.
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
           COMPUTE A ROUNDED = 0.25 - T31 / 10
           MOVE A TO A-ED
           DISPLAY A-ED
           COMPUTE A ROUNDED D = 0.25 - T31 / 10
           MOVE A TO A-ED
           MOVE D TO C-ED
           DISPLAY A-ED " " C-ED
           STOP RUN.
