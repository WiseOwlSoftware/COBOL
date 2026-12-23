      *>--- conformance-case
      *> id: 2014-DOC-A_1-172
      *> rules: [2014-DOC-A.1-172]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1: the internal representation of a standard
      *> intermediate data item is the implementor's, "as long as the results
      *> conform to the rules". 2014-DOC-A.1-172: a decimal significand and a
      *> power-of-ten exponent, each result truncated to 32 significant
      *> digits (§2014:8.8.1.3.1.1).
      *>  THIRD   1 / 3 is 0.33333333333333333333333333333333 (32 threes),
      *>          times 3 it is 1 - 10 ** -32, so the difference is 10 ** -32
      *>          and times 10 ** 32 it is 1. A binary representation, or
      *>          more or fewer digits, gives another value.
      *>  DIGITS  2 / 3 is truncated to 32 sixes, so 2 / 3 less 30 sixes is
      *>          66 * 10 ** -32; rounded it would be 67.
      *>  TENTH   0.1 is held exactly in decimal: ten of them are 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A1172.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(17) VALUE 10000000000000000.
       01 R PIC 9(3)V9(3).
       01 E PIC ZZ9.9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = (1 - 1 / 3 * 3) * T * T.
           MOVE R TO E.
           DISPLAY "THIRD  " E.
           COMPUTE R = (2 / 3 - 0.666666666666666666666666666666)
               * T * T.
           MOVE R TO E.
           DISPLAY "DIGITS " E.
           COMPUTE R = (1 - (0.1 + 0.1 + 0.1 + 0.1 + 0.1
               + 0.1 + 0.1 + 0.1 + 0.1 + 0.1)) * T * T.
           MOVE R TO E.
           DISPLAY "TENTH  " E.
           STOP RUN.
