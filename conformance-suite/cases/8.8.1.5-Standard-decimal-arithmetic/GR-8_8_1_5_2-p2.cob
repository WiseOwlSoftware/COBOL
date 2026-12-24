      *>--- conformance-case
      *> id: GR-8_8_1_5_2-p2
      *> rules: [GR-8.8.1.5.2-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-1, A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.1.5.2 (Standard-decimal arithmetic). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.8.1.5.2: every decimal128 value is held exactly: the
      *> largest and the smallest positive value, and 34 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D88152.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF 9.999999999999999999999999999999999E+6144 * 1 >
              9.999999999999999999999999999999998E+6144
               DISPLAY "BIG KEPT" ELSE DISPLAY "BIG LOST" END-IF
           IF 1.0E-6176 * 1 > 0
               DISPLAY "TINY KEPT" ELSE DISPLAY "TINY LOST" END-IF
           IF 1.234567890123456789012345678901234E+0 + 0 >
              1.234567890123456789012345678901233E+0
               DISPLAY "34 KEPT" ELSE DISPLAY "34 LOST" END-IF
           STOP RUN.
