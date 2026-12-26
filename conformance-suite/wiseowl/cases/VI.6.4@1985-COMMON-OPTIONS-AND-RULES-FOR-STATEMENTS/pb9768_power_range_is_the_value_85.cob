      *>--- conformance-case
      *> id: pb9768_power_range_is_the_value_85
      *> rules: [1985-GR-VI.6.4.2-3, 1985-GR-VI.6.2.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB9768: pb9768_power_range_is_the_value at COBOL-85,
      *> whose size error condition is one of the RESULT: "If, after
      *> radix point alignment, the absolute value of a result exceeds
      *> the largest value that can be contained in the associated
      *> resultant identifier, a size error condition exists"
      *> (1985:VI.6.4.2 (3)). The powers L1 to L9 fit D and F, and the
      *> values near zero store zero, whatever number of digits the
      *> exact power has; S1 and S2 fit no receiver. The expected
      *> values are derived there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9768R85.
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
       END PROGRAM PB9768R85.
