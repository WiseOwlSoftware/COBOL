      *>--- conformance-case
      *> id: pb7030_composite_18_digits_85
      *> rules: [1985-SR-VI.6.4.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.4 SR2 - the maximum size of an operand is 18
      *> decimal digits and the composite of operands, the operands
      *> superimposed and aligned on their decimal points, must not
      *> exceed 18 digits; exactly 18 is legal. L1: an 18 digit
      *> operand, 999999999999999998 + 1 is 999999999999999999. L2: two
      *> operands of 9 integer and 9 fraction digits (composite 9 + 9 =
      *> 18): 123456789.123456789 + 1.000000001 is 123456790.123456790.
      *> L3: SUBTRACT on the same 18 digit item gives back
      *> 999999999999999998 after subtracting 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030F1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9(18) VALUE 999999999999999998.
       01  P PIC 9(9)V9(9) VALUE 123456789.123456789.
       01  Q PIC 9(9)V9(9) VALUE 1.000000001.
       01  PE PIC 9(9).9(9).
       01  XA PIC X(18).
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO X.
           MOVE X TO XA
           DISPLAY "L1 " XA.
           ADD Q TO P.
           MOVE P TO PE.
           DISPLAY "L2 " PE.
           SUBTRACT 1 FROM X.
           MOVE X TO XA
           DISPLAY "L3 " XA.
           STOP RUN.
