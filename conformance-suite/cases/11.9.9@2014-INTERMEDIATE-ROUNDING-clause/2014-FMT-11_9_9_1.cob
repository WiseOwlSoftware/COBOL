      *>--- conformance-case
      *> id: 2014-FMT-11_9_9_1
      *> rules: [2014-FMT-11.9.9.1]
      *> accept: [2014]
      *> requires: [2014-A.3-3, 2014-A.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.9.9.1 (INTERMEDIATE ROUNDING clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF021.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = 1 / 3
               ON SIZE ERROR DISPLAY "SIZE"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           STOP RUN.
