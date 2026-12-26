      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_1-p2
      *> rules: [2014-GR-8.8.1.3.1.3.1-p2]
      *> accept: [2014]
      *> requires: [A.3-10, A.3-14, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.1 p2: when an intermediate data item "is
      *> being moved to a resultant-identifier for which the ROUNDED
      *> phrase is specified, the number of digits to which rounding
      *> occurs is as specified in 14.7.3, ROUNDED phrase": one
      *> rounding, to the one decimal of W.
      *> NEAR: .25 less 5 units of the 32nd decimal is .2499...95, 32
      *> digits, so the intermediate data item holds it exactly. Nearest
      *> to it in one decimal is .2.
      *> AWAY: .2 plus one unit of the 32nd decimal, held exactly too, is
      *> above .2, and AWAY-FROM-ZERO gives .3.
      *> Fails if the value is rounded to 31 digits or fewer first: then
      *> .25 gives .3 and .2 stays .2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDP.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO.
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
