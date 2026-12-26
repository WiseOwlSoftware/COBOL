      *>--- conformance-case
      *> id: pb9768_power_range_is_the_value
      *> rules: [GR-8.8.1.3-p1, DOC-A.1-123, DOC-A.1-179]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB9768. A size error by the range of an intermediate
      *> data item is one of its VALUE: "if native arithmetic is in
      *> effect and the implementor defines that the range of values
      *> allowed for the intermediate data item is to be checked, when
      *> an arithmetic operation on the intermediate data item would
      *> cause the new value to be outside of the allowed range"
      *> (ISO 14.7.5 5)).
      *> WiseOwl COBOL's range is a magnitude below 10 ** 6145, with
      *> no bound toward zero (DOC-A.1-179). The number of digits the
      *> exact power has is no reason for a size error: 1.000001 to
      *> the power 215000 has 1 290 001 digits and is 1.2398.
      *>
      *> EXPECTED VALUES (Python decimal, 60 digits), truncated at the
      *> receiver's four places:
      *>   L1  1.00000001 ** 999999999         = 22026.46447...
      *>   L2  1.000001 ** 215000              = 1.23986...
      *>   L3  (1.000001 ** 500) ** 500        = 1.28402...
      *>   L4  L3's power by itself            = 1
      *>   L5  (1 / 1.000001) ** 215000        = 0.80654...; the
      *>       quotient is exact to 14 places or more, so its power is
      *>       right to 8
      *>   L6  1.000001 ** -215000             = 0.80654...
      *>   L7  (1.000001 * 1.000001) ** 110000 = 1.24607...
      *>   L8  -1.000001 to an odd power       = -1.23986...
      *>   L9  0.99999999 ** 999999999         = 0.0000453999..., six
      *>       digits after four zeros
      *> A power near zero stores zero and raises nothing, compares
      *> with zero as what it is, and leaves a sum what it was:
      *>   Z1  0.5 ** 999999999, Z2 2 ** -999999999, Z3 2 ** -30000
      *>   Z4  2 ** -999999999 > 0
      *>   Z5  7 + 2 ** -999999999 = 7.0000, truncated
      *> A power past the range is a size error whatever its exponent:
      *>   S1  2 ** 999999999, S2 0.5 ** -999999999
      *> The receiver of each line holds 7 before it, which a size
      *> error leaves there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9768.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TINY-STEP PIC 9V9(8) VALUE 1.00000001.
       01 BELOW-ONE PIC 9V9(8) VALUE 0.99999999.
       01 Y PIC 9V9(6) VALUE 1.000001.
       01 M PIC S9V9(6) VALUE -1.000001.
       01 H PIC 9V9 VALUE 0.5.
       01 X PIC 9(9) VALUE 999999999.
       01 N PIC 9(9) VALUE 215000.
       01 N-ODD PIC 9(9) VALUE 215001.
       01 K PIC 9(9) VALUE 500.
       01 D PIC S9(5)V9(4).
       01 D-E PIC -9(5).9(4).
       01 F PIC SV9(10).
       01 F-E PIC -.9(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO D.
           COMPUTE D = TINY-STEP ** X
               ON SIZE ERROR DISPLAY "L1 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "L1 " D-E.
           MOVE 7 TO D.
           COMPUTE D = Y ** N
               ON SIZE ERROR DISPLAY "L2 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "L2 " D-E.
           MOVE 7 TO D.
           COMPUTE D = (Y ** K) ** K
               ON SIZE ERROR DISPLAY "L3 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "L3 " D-E.
           MOVE 7 TO D.
           COMPUTE D = (Y ** K) ** K / (Y ** K) ** K
               ON SIZE ERROR DISPLAY "L4 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "L4 " D-E.
           MOVE 7 TO D.
           COMPUTE D = (1 / Y) ** N
               ON SIZE ERROR DISPLAY "L5 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "L5 " D-E.
           MOVE 7 TO D.
           COMPUTE D = Y ** (- N)
               ON SIZE ERROR DISPLAY "L6 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "L6 " D-E.
           MOVE 7 TO D.
           COMPUTE D = (Y * Y) ** 110000
               ON SIZE ERROR DISPLAY "L7 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "L7 " D-E.
           MOVE 7 TO D.
           COMPUTE D = M ** N-ODD
               ON SIZE ERROR DISPLAY "L8 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "L8 " D-E.
           MOVE .7 TO F.
           COMPUTE F = BELOW-ONE ** X
               ON SIZE ERROR DISPLAY "L9 SIZE ERROR".
           MOVE F TO F-E.
           DISPLAY "L9 " F-E.
           MOVE 7 TO D.
           COMPUTE D = H ** X
               ON SIZE ERROR DISPLAY "Z1 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "Z1 " D-E.
      *> No SIZE ERROR phrase: nothing ends the run unit.
           MOVE 7 TO D.
           COMPUTE D = 2 ** (- X).
           MOVE D TO D-E.
           DISPLAY "Z2 " D-E.
           MOVE 7 TO D.
           COMPUTE D = 2 ** (-30000)
               ON SIZE ERROR DISPLAY "Z3 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "Z3 " D-E.
           IF 2 ** (- X) > 0
               DISPLAY "Z4 GREATER"
           ELSE
               DISPLAY "Z4 NOT GREATER".
           MOVE 1 TO D.
           COMPUTE D = 7 + 2 ** (- X)
               ON SIZE ERROR DISPLAY "Z5 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "Z5 " D-E.
           MOVE 7 TO D.
           COMPUTE D = 2 ** X
               ON SIZE ERROR DISPLAY "S1 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "S1 " D-E.
           COMPUTE D = H ** (- X)
               ON SIZE ERROR DISPLAY "S2 SIZE ERROR".
           MOVE D TO D-E.
           DISPLAY "S2 " D-E.
           STOP RUN.
       END PROGRAM PB9768.
