      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_3-p1
      *> rules: [2002-GR-8.8.4.1.1.3-p1, 2014-GR-8.8.4.1.1.3-p1,
      *>    2014-GR-8.8.4.1.1.3-p2, GR-8.8.4.2.4-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.3 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The comparison is "with respect to the algebraic value of the
      *> operands": -125 is less than 125 and not equal to it. A
      *> comparison of the magnitudes finds them equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(4) USAGE DISPLAY VALUE 125.
       01 B  PIC S9(9) USAGE BINARY VALUE 125.
       01 C  PIC S9(7) USAGE PACKED-DECIMAL VALUE 125.
       01 M  PIC S9(4) VALUE -125.
       01 Z1 PIC S9 VALUE ZERO.
       01 Z2 PIC 9 VALUE ZERO.
       PROCEDURE DIVISION.
           IF A = B
              DISPLAY "AB EQUAL"
           ELSE
              DISPLAY "AB UNEQUAL"
           END-IF
           IF B = C
              DISPLAY "BC EQUAL"
           ELSE
              DISPLAY "BC UNEQUAL"
           END-IF
           IF A = 0000125.000
              DISPLAY "LIT EQUAL"
           ELSE
              DISPLAY "LIT UNEQUAL"
           END-IF
           IF Z1 = Z2
              DISPLAY "ZERO EQUAL"
           ELSE
              DISPLAY "ZERO UNEQUAL"
           END-IF
           IF Z2 = -0
              DISPLAY "NEGZERO EQUAL"
           ELSE
              DISPLAY "NEGZERO UNEQUAL"
           END-IF
           IF M < A
              DISPLAY "NEGATIVE LESS"
           ELSE
              DISPLAY "NEGATIVE NOT LESS"
           END-IF
           IF M NOT = C
              DISPLAY "NEGATIVE UNEQUAL"
           ELSE
              DISPLAY "NEGATIVE EQUAL"
           END-IF
           STOP RUN.
