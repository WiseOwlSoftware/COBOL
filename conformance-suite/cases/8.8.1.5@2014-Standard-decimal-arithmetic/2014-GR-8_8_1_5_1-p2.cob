      *>--- conformance-case
      *> id: 2014-GR-8_8_1_5_1-p2
      *> rules: [2014-GR-8.8.1.5.1-p2, 2014-GR-8.8.1.5.1-2,
      *>    GR-8.8.1.5.2-2]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-3, A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.5.1 p2 (Standard-decimal arithmetic). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:8.8.1.5.1 GR2, §2023:8.8.1.5.2 GR2: "The size error
      *> condition is set to exist
      *> and the EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW exception
      *> condition is set to exist if the value is too large or too
      *> small, respectively, to be contained in an item in decimal128
      *> format." The greatest value is just below 1.0E+6145 and the
      *> smallest nonzero one is 1.0E-6176. TOP and BOTTOM reach
      *> 1.0E+6144 and 1.0E-6176 on the way and give 1. OVER reaches
      *> 1.0E+6145 and UNDER 1.0E-6178: a compiler whose intermediate
      *> item holds a wider range gives 1 there too.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDRNG.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(4).
       01  T-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE T = 9.999999999999999999999999999999999E+6144
               / 1.0E+6111
               - 9.999999999999999999999999999999E+33
               ON SIZE ERROR DISPLAY "MAX SIZE"
               NOT ON SIZE ERROR
               MOVE T TO T-E
               DISPLAY "MAX " T-E
           END-COMPUTE
           COMPUTE T = (1.0E-6176 * 1.0E+100) / 1.0E-6076
               ON SIZE ERROR DISPLAY "MIN SIZE"
               NOT ON SIZE ERROR
               MOVE T TO T-E
               DISPLAY "MIN " T-E
           END-COMPUTE
           COMPUTE T = (1.234567890123456789012345678901234E-6143
               - (1.234567890123456789012345678901234E-6143
                  / 10) * 10)
               / 1.0E-6176
               ON SIZE ERROR DISPLAY "SUBN SIZE"
               NOT ON SIZE ERROR
               MOVE T TO T-E
               DISPLAY "SUBN " T-E
           END-COMPUTE
           COMPUTE T = 1.0E+6143 * 10 / 1.0E+6144
               ON SIZE ERROR DISPLAY "TOP SIZE"
               NOT ON SIZE ERROR
               MOVE T TO T-E
               DISPLAY "TOP " T-E
           END-COMPUTE
           COMPUTE T = 1.0E+6144 * 10 / 1.0E+6144
               ON SIZE ERROR
               DISPLAY "OVER " FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR
               MOVE T TO T-E
               DISPLAY "OVER " T-E
           END-COMPUTE
           COMPUTE T = 1.0E-6175 / 10 * 1.0E+6144 * 1.0E+32
               ON SIZE ERROR DISPLAY "BOTTOM SIZE"
               NOT ON SIZE ERROR
               MOVE T TO T-E
               DISPLAY "BOTTOM " T-E
           END-COMPUTE
           COMPUTE T = 1.0E-6176 / 100 * 1.0E+6144 * 1.0E+34
               ON SIZE ERROR
               DISPLAY "UNDER " FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR
               MOVE T TO T-E
               DISPLAY "UNDER " T-E
           END-COMPUTE
           STOP RUN.
