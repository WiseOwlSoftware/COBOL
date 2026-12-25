      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_2-p2
      *> rules: [2014-GR-8.8.1.3.1.3.2-p2, 2014-GR-8.8.1.3.1.3.2-3]
      *> accept: [2014]
      *> requires: [A.3-10, A.3-14, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.2 p2 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The rule: "When a standard intermediate data item is being
      *> moved to a resultant-identifier for which the ROUNDED phrase is
      *> specified, the number of digits to which rounding occurs is as
      *> specified in 14.7.3, ROUNDED phrase." So INTERMEDIATE ROUNDING
      *> IS NEAREST-EVEN does not round to 31 digits first.
      *> NEAR: .25 - 5E-32 has 32 digits and lies below the tie, so
      *> NEAREST-AWAY-FROM-ZERO gives 0.2. Rounded to 31 digits first it
      *> is .25, the even neighbor, and then 0.3.
      *> AWAY: .2 + 1E-32 lies above .2, so AWAY-FROM-ZERO gives 0.3.
      *> Rounded to 31 digits first it is .2, and then 0.2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RND14P2.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TIE  PIC V99 VALUE .25.
       01 LOW  PIC V9 VALUE .2.
       01 T31  PIC V9(31) VALUE .0000000000000000000000000000001.
       01 W    PIC 9V9.
       01 E    PIC 9.9.
       PROCEDURE DIVISION.
           COMPUTE W ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO
               = TIE - T31 / 2
           MOVE W TO E
           DISPLAY "NEAR " E
           COMPUTE W ROUNDED MODE IS AWAY-FROM-ZERO
               = LOW + T31 / 10
           MOVE W TO E
           DISPLAY "AWAY " E
           STOP RUN.
