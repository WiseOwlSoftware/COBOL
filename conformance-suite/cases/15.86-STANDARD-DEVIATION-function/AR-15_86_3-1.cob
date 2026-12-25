      *>--- conformance-case
      *> id: AR-15_86_3-1
      *> rules: [AR-15.86.3-1, RV-15.6-T21.80, RV-15.86.1-p2,
      *>    2014-AR-15.80.2-1, 2014-RV-15.80.3-1, 2014-RV-15.6-T22.74,
      *>    2014-FMT-15.80.1,
      *>    FMT-15.86.2, 2002-RV-15.5-T22.65, 2002-FMT-15.70.1,
      *>    RV-15.86.4-1, 2002-RV-15.70.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.86.3 AR1 (STANDARD-DEVIATION function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> WS-B has a decimal place: an argument need not be an integer
      *> (§2023:15.6 Table 21, Num1). In the last reference one has a
      *> fraction that is not zero: the mean of 0.5 and 2 is 1.25 and
      *> each lies 0.75 from it. A compiler that truncates the
      *> arguments gives 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC 9 VALUE 2.
       01 WS-B    PIC 9V9 VALUE 4.
       01 WS-SD   PIC 9.99.
       01 WS-SD1  PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE WS-SD ROUNDED =
               FUNCTION STANDARD-DEVIATION(WS-A WS-B 4 4 5 5 7 9)
           DISPLAY WS-SD
           COMPUTE WS-SD1 ROUNDED =
               FUNCTION STANDARD-DEVIATION(7)
           DISPLAY WS-SD1
           COMPUTE WS-SD ROUNDED =
               FUNCTION STANDARD-DEVIATION(0.5 2)
           DISPLAY WS-SD
           STOP RUN.
