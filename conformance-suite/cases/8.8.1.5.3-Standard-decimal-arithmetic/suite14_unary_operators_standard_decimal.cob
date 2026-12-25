      *>--- conformance-case
      *> id: suite14_unary_operators_standard_decimal
      *> rules: [2014-GR-8.8.1.5.2-p1, GR-8.8.1.5.3-p1, GR-8.8.1.5.2-p1,
      *>    2014-GR-8.8.1.5.1-p1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.5.2 (§2023:8.8.1.5.3): under standard-decimal
      *> arithmetic "Unary plus and unary minus are performed as
      *> specified in" the Sign bit operations of ISO/IEC/IEEE 60559:
      *> plus copies the operand, minus reverses its sign, and neither
      *> changes a digit.
      *> M is -1. -M is 1, +M is -1, and -M + (+M) - (-T) with T = 3 is
      *> 3. The 34 digits of T / 7 are the same with the sign reversed,
      *> so the sum of the quotient and its negation is zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W91A08DA.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M PIC S9 VALUE -1.
       01  T PIC 9 VALUE 3.
       01  R PIC -9.9(30).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = - M
           DISPLAY R (1:4)
           COMPUTE R = + M
           DISPLAY R (1:4)
           COMPUTE R = - M + (+ M) - (- T)
           DISPLAY R (1:4)
           COMPUTE R = (- (T / 7) + T / 7) * 10 ** 34
           DISPLAY R (1:4)
           STOP RUN.
