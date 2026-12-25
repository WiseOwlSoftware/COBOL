      *>--- conformance-case
      *> id: 2014-FMT-14_9_40_1
      *> rules: [2014-FMT-14.9.40.1, FMT-14.9.44.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.2 (§2014:14.9.40.1): the phrases ON SIZE ERROR and NOT
      *> ON SIZE ERROR stand in choice indicators, and "The alternatives
      *> may be specified in any order" (§2023:5.2.6.4). Here NOT ON
      *> SIZE ERROR stands first in each statement.
      *> Format 2: -9 - 1 = -10 does not fit PIC 9, so ON SIZE ERROR
      *> runs; 9 - 1 = 8 fits, so NOT ON SIZE ERROR runs. Format 3 (the
      *> CORRESPONDING phrase): 9 - 3 = 6 fits, NOT ON SIZE ERROR runs.
      *> Fails if the reversed order is refused, or the wrong phrase runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF077.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 9 VALUE 8.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 0.
       01 G1.
           05 X PIC 9 VALUE 9.
       01 G2.
           05 X PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT 1 FROM -9 GIVING R
               NOT ON SIZE ERROR DISPLAY "1 FITS"
               ON SIZE ERROR DISPLAY "1 SIZE"
           END-SUBTRACT
           SUBTRACT 1 FROM 9 GIVING R
               NOT ON SIZE ERROR DISPLAY "2 FITS"
               ON SIZE ERROR DISPLAY "2 SIZE"
           END-SUBTRACT
           SUBTRACT CORRESPONDING G2 FROM G1
               NOT ON SIZE ERROR DISPLAY "3 FITS"
               ON SIZE ERROR DISPLAY "3 SIZE"
           END-SUBTRACT
           STOP RUN.
