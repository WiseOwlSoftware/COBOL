      *>--- conformance-case
      *> id: 2014-FMT-14_9_35_1-2
      *> rules: [2014-FMT-14.9.35.1]
      *> accept: [2014]
      *> requires: [2014-A.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.1 (SET statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF089.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC S9(3).
       01 E PIC -999.
       01 F USAGE FLOAT-BINARY-64.
       01 G USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF S TO FARTHEST-FROM-ZERO
               IN-ARITHMETIC-RANGE SIGN NEGATIVE
           MOVE S TO E
           DISPLAY E
           SET CONTENT OF S TO FARTHEST-FROM-ZERO
               IN-ARITHMETIC-RANGE SIGN POSITIVE
           MOVE S TO E
           DISPLAY E
           SET CONTENT OF F TO FLOAT-INFINITY SIGN POSITIVE
           SET CONTENT OF G TO FLOAT-INFINITY
           IF F = G AND F > 0 DISPLAY "PINF" END-IF
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER SIGN POSITIVE
           IF F NOT = F DISPLAY "NAN" END-IF
           STOP RUN.
