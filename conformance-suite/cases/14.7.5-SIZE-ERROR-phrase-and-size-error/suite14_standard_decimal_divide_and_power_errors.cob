      *>--- conformance-case
      *> id: suite14_standard_decimal_divide_and_power_errors
      *> rules: [GR-14.7.5-1, GR-14.7.5-2, 2014-GR-14.7.4-1,
      *>    2014-GR-14.7.4-2, GR-8.8.1.2-6, 2014-GR-8.8.1.1-6,
      *>    FMT-14.9.12.2]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 GR1: "if the rules for evaluation of
      *> exponentiation are violated"
      *> §2014:14.7.4 GR2: "if the divisor in a divide operation or in a
      *> DIVIDE statement is zero"
      *> Under standard-decimal arithmetic a zero divisor and each
      *> violation of the rules of exponentiation (zero to the power
      *> zero, zero to a negative power, a negative base with a
      *> noninteger exponent) are size errors, and the resultant keeps
      *> its value; a negative base with an integer exponent is allowed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKFJAUW.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 N PIC S9 VALUE -2.
       01 R PIC S9(4)V99 VALUE 7.
       01 E PIC -(4)9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = 10 / Z
               ON SIZE ERROR DISPLAY "DIVISOR ZERO"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           COMPUTE R = Z ** Z
               ON SIZE ERROR DISPLAY "0 ** 0"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           COMPUTE R = Z ** N
               ON SIZE ERROR DISPLAY "0 ** -2"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           COMPUTE R = N ** 0.5
               ON SIZE ERROR DISPLAY "-2 ** 0.5"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           COMPUTE R = N ** 3
               ON SIZE ERROR DISPLAY "CUBE"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           MOVE R TO E
           DISPLAY E
           DIVIDE 5 BY Z GIVING R
               ON SIZE ERROR DISPLAY "DIVIDE"
           END-DIVIDE
           MOVE R TO E
           DISPLAY E
           STOP RUN.
