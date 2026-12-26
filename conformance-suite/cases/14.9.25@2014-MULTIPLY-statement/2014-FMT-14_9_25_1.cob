      *>--- conformance-case
      *> id: 2014-FMT-14_9_25_1
      *> rules: [2014-FMT-14.9.25.1, FMT-14.9.26.2, 2002-FMT-14.8.25.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.26.2 (§2014:14.9.25.1): the phrases ON SIZE ERROR and NOT
      *> ON SIZE ERROR stand in choice indicators, and "The alternatives
      *> may be specified in any order" (§2023:5.2.6.4). Here NOT ON
      *> SIZE ERROR stands first in each statement.
      *> Format 2: 7 * 8 = 56 does not fit PIC 9, so ON SIZE ERROR runs;
      *> 2 * 3 = 6 fits, so NOT ON SIZE ERROR runs.
      *> Fails if the reversed order is refused, or the wrong phrase runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF078.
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
           MULTIPLY A BY B GIVING R
               NOT ON SIZE ERROR DISPLAY "1 FITS"
               ON SIZE ERROR DISPLAY "1 SIZE"
           END-MULTIPLY
           MULTIPLY 2 BY 3 GIVING R
               NOT ON SIZE ERROR DISPLAY "2 FITS"
               ON SIZE ERROR DISPLAY "2 SIZE"
           END-MULTIPLY
           STOP RUN.
