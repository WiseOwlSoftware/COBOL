      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_6-1
      *> rules: [2014-GR-8.8.1.3.6-1, 2002-GR-8.8.1.3.6-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.6 GR1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGZE.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC S9(3)V9(3) VALUE 7.5.
       01 M PIC S9(3)V9(3) VALUE -3.25.
       01 Z PIC S9 VALUE 0.
       01 R PIC 9.9(4).
       PROCEDURE DIVISION.
      *> A zero exponent gives (1) for every operand-1 but zero:
      *> positive, negative, a fraction.
           COMPUTE R = P ** 0
           DISPLAY "POS " R
           COMPUTE R = M ** Z
           DISPLAY "NEG " R
           COMPUTE R = 0.125 ** 0.000
           DISPLAY "FRAC " R
           IF P ** Z = 1 DISPLAY "EXACT EQ"
           ELSE DISPLAY "EXACT NE" END-IF
      *> R has no sign and holds 1 before the second COMPUTE statement;
      *> the relation tells 1 from -1 and from a size error.
           IF M ** Z = 1 DISPLAY "NEG EQ"
           ELSE DISPLAY "NEG NE" END-IF
           STOP RUN.
