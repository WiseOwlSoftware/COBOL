      *>--- conformance-case
      *> id: 2014-GR-8_8_1_5_3-1
      *> rules: [2014-GR-8.8.1.5.3-1]
      *> accept: [2014]
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.5.3 GR1 (Standard-decimal arithmetic). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDZE.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC S9(3)V9(3) VALUE 7.5.
       01 M PIC S9(3)V9(3) VALUE -3.25.
       01 Z PIC S9 VALUE 0.
       01 R PIC 9V9(4).
       01  R-E PIC 9.9999.
       PROCEDURE DIVISION.
           COMPUTE R = P ** 0
           MOVE R TO R-E
           DISPLAY "POS " R-E
           COMPUTE R = M ** Z
           MOVE R TO R-E
           DISPLAY "NEG " R-E
           COMPUTE R = 0.125 ** 0.000
           MOVE R TO R-E
           DISPLAY "FRAC " R-E
           IF P ** Z = 1 DISPLAY "EXACT EQ"
           ELSE DISPLAY "EXACT NE" END-IF
      *> R has no sign and holds 1 before the second COMPUTE statement;
      *> the relation tells 1 from -1 and from a size error.
           IF M ** Z = 1 DISPLAY "NEG EQ"
           ELSE DISPLAY "NEG NE" END-IF
           STOP RUN.
