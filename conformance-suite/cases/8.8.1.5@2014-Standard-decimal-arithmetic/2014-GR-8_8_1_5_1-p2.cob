      *>--- conformance-case
      *> id: 2014-GR-8_8_1_5_1-p2
      *> rules: [2014-GR-8.8.1.5.1-p2]
      *> accept: [2014]
      *> requires: [2014-A.3-1, 2014-A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.5.1 p2 (Standard-decimal arithmetic). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           STOP RUN.
