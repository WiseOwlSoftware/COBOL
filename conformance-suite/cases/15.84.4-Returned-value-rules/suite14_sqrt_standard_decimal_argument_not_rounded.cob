      *>--- conformance-case
      *> id: suite14_sqrt_standard_decimal_argument_not_rounded
      *> rules: [2014-RV-15.78.3-1, RV-15.84.4-1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:15.78.3 RV1: "When standard arithmetic, standard-binary
      *> arithmetic, or standard-decimal arithmetic is in effect,
      *> argument-1 is not rounded."
      *> The argument is 1 and 3 in the 33rd decimal place, 34
      *> significant digits, all of which a standard-decimal
      *> intermediate holds. Its square root is 1 and 1.5 in that place,
      *> so the root rounded to 34 digits is above 1. A compiler that
      *> rounds the argument to 31 digits, the limit of an item, takes
      *> the root of 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WD9ILE5.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4)V9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = (FUNCTION SQRT(1 + 3 * 10 ** -33) - 1)
               * 10 ** 33
           IF R > 0
               DISPLAY "NOT ROUNDED"
           ELSE
               DISPLAY "ROUNDED"
           END-IF
           STOP RUN.
