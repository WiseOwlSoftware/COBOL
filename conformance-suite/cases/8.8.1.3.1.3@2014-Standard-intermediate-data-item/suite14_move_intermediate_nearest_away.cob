      *>--- conformance-case
      *> id: suite14_move_intermediate_nearest_away
      *> rules: [2014-GR-8.8.1.3.1.3.1-3]
      *> accept: [2014]
      *> requires: [A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.1 GR3: the intermediate item is rounded to
      *> 31 digits "When a standard intermediate data item is being
      *> moved to a resultant-identifier for which the ROUNDED phrase
      *> has not been specified. Rounding of a standard intermediate
      *> data item may cause the size error condition to be raised".
      *> D holds 31 nines. D + .4 is rounded to D. D + .5 is midway and
      *> is rounded away from zero to 10 to the power 31, which X
      *> cannot hold, so the size error condition exists and X keeps 1.
      *> 2 / 3 is rounded to 31 digits, 30 sixes and a 7, and then
      *> truncated to the 30 decimals of Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6BADB52.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC 9(31) VALUE 9999999999999999999999999999999.
       01  X PIC 9(31).
       01  X-E PIC Z(30)9.
       01  Y PIC 9V9(30).
       01  Y-E PIC 9.9(30).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO X
           COMPUTE X = D + .4
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY X-E
           MOVE 1 TO X
           COMPUTE X = D + .5
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE Y = 2 / 3
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
