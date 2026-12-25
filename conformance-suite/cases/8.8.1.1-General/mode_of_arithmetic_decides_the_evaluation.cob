      *>--- conformance-case
      *> id: mode_of_arithmetic_decides_the_evaluation
      *> rules: [GR-8.8.1.1-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.1: "Evaluation rules for arithmetic expressions
      *> depend on the mode of arithmetic in effect." Here it is
      *> standard-decimal arithmetic, whose operations have 34 digits
      *> (§2023:8.8.1.5.1, §2023:8.8.1.5.2). 1 / 3 is 0.333... with 34
      *> digits 3; times 3 it is 0.999... with 34 digits 9, which is
      *> not 1. The difference to 1 is 10 ** -34, exactly; multiplied
      *> by 1.0E+34 it is 1 (a power with an exponent above 4 would be
      *> the implementor's, §2023:8.8.1.5.4 GR2). 0.1 + 0.2 is exactly
      *> 0.3.
      *> Fails if the expression is evaluated by another method than
      *> that of the mode in effect: with binary fractions 0.1 + 0.2 is
      *> not 0.3, with another number of digits the difference is
      *> another number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BMODE.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ONE PIC 9 VALUE 1.
       01  THREE PIC 9 VALUE 3.
       01  T1 PIC V9 VALUE 0.1.
       01  T2 PIC V9 VALUE 0.2.
       01  T3 PIC V9 VALUE 0.3.
       01  R PIC S9(5)V9(3).
       01  E PIC -(5)9.999.
       PROCEDURE DIVISION.
       MAIN-P.
           IF ONE / THREE * THREE = ONE DISPLAY "1 EQUAL"
           ELSE DISPLAY "1 UNEQUAL" END-IF
           COMPUTE R = (ONE - ONE / THREE * THREE) * 1.0E+34
           MOVE R TO E
           DISPLAY "2 " E
           IF T1 + T2 = T3 DISPLAY "3 EQUAL"
           ELSE DISPLAY "3 UNEQUAL" END-IF
           STOP RUN.
