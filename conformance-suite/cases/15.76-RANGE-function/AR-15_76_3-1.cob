      *>--- conformance-case
      *> id: AR-15_76_3-1
      *> rules: [AR-15.76.3-1, RV-15.6-T21.70, RV-15.76.1-T1.2,
      *>    2014-AR-15.71.2-1, 2014-RV-15.71.3-1, RV-15.76.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.76.3 AR1 (RANGE function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 7.
       01 C PIC 9 VALUE 2.
       01 D PIC 9V99 VALUE 1.50.
       01 E PIC 9V99 VALUE 4.25.
       01 W PIC 99.
       01 X PIC 9.99.
       01  W-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION RANGE (A B C)
           MOVE W TO W-E
           DISPLAY W-E
           COMPUTE X = FUNCTION RANGE (D E)
           DISPLAY X
           STOP RUN.
