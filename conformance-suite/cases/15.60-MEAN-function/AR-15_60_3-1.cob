      *>--- conformance-case
      *> id: AR-15_60_3-1
      *> rules: [AR-15.60.3-1, RV-15.6-T21.54, 2014-AR-15.56.2-1,
      *>    2014-RV-15.6-T22.50]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.60.3 AR1 (MEAN function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MEANTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A        PIC 9 VALUE 2.
       01 B        PIC 9 VALUE 4.
       01 C        PIC 9 VALUE 9.
       01 W        PIC 99.
       01 X        PIC 9V9.
       01 XE       PIC 9.9.
       01  W-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION MEAN (A B C)
           MOVE W TO W-E
           DISPLAY W-E
           COMPUTE X = FUNCTION MEAN (1 2)
           MOVE X TO XE
           DISPLAY XE
           STOP RUN.
