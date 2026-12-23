      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-size-exact
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SIZE-OVERFLOW, the exact intermediate of native fixed-
      *>   point operands. A sum, a difference, a negation and a
      *>   product past 128 bits have their exact value, so no
      *>   condition exists: comparisons see it, and a receiver takes
      *>   its low-order digits. X holds 2 ** 127 - 1 =
      *>   170141183460469231731687303715884105727.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63UE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(31) COMP-5.
       01 Y PIC S9(31) COMP-5.
       01 R PIC S9(5) SIGN IS TRAILING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X = 2 ** 126 - 1 + 2 ** 126.
           COMPUTE Y = - X - 1.
           IF X + 1 > 0 DISPLAY "SUM POSITIVE".
           COMPUTE R = X + 1.
           DISPLAY R.
           IF Y - 1 < 0 DISPLAY "DIFFERENCE NEGATIVE".
           COMPUTE R = Y - 1.
           DISPLAY R.
           IF - Y > X DISPLAY "NEGATION GREATER".
           COMPUTE R = X * 2.
           DISPLAY R.
           ADD X X 1 GIVING R.
           DISPLAY R.
           STOP RUN.
