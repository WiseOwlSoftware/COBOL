      *>--- conformance-case
      *> id: 2002-GR-13_16_60_3-3
      *> rules: [2002-GR-13.16.60.3-3, 2014-GR-13.18.62.3-2,
      *>    2014-GR-13.18.62.3-3, GR-13.18.62.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.3 GR3 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR6:
      *> when neither ERROR nor NO ERROR takes effect and identifier-2
      *> is in the VALIDATE operand, the item is initialized by an
      *> implicit INITIALIZE, so S-N becomes a space; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSNOERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 F-A PIC 9.
          05 F-B PIC 9.
       01 STAT.
          05 S-A PIC X VALIDATE-STATUS IS "Y" WHEN NO ERROR
                FOR F-A.
          05 S-B PIC X VALIDATE-STATUS IS "C" WHEN NO ERROR
                ON CONTENT FOR F-B.
          05 S-E PIC X VALIDATE-STATUS IS "E" WHEN ERROR
                ON FORMAT FOR F-B.
          05 S-N PIC X VALIDATE-STATUS IS "N" WHEN NO ERROR
                FOR F-B.
       PROCEDURE DIVISION.
           MOVE "5X" TO REC
           MOVE ALL "-" TO STAT
           VALIDATE REC
           DISPLAY "S-A=" S-A
           DISPLAY "S-B=" S-B
           DISPLAY "S-E=" S-E
           DISPLAY "S-N=[" S-N "]"
           STOP RUN.
