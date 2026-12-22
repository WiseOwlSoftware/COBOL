      *>--- conformance-case
      *> id: 2014-FMT-14_9_40_1
      *> rules: [2014-FMT-14.9.40.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.40.1 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
