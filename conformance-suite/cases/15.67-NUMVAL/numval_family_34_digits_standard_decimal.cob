      *>--- conformance-case
      *> id: numval_family_34_digits_standard_decimal
      *> rules: [AR-15.67.3-4, AR-15.68.3-7, AR-15.69.3-3,
      *>    2014-AR-15.62.2-4, 2014-AR-15.63.2-8, 2014-AR-15.64.2-3]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:15.62.2 AR4 (NUMVAL) and §2014:15.63.2 AR8 (NUMVAL-C):
      *> "If standard-decimal arithmetic is in effect, the total number
      *> of digits in argument-1 shall not exceed 34." §2014:15.64.2
      *> AR3 (NUMVAL-F) says it of the digits in the significand. The
      *> legal side is the largest number: 34 digits, for NUMVAL-F with
      *> an exponent whose digits do not count.
      *>
      *> A standard-decimal intermediate data item holds 34 digits, so
      *> each value is exact. The program compares it with the sum of a
      *> literal of 25 digits and one of 9, exact as well, and with the
      *> same sum one unit lower in the 34th digit, which a value
      *> rounded to fewer digits cannot tell apart from it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E25.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  HI PIC 9(25) VALUE 1234567890123456789012345.
       01  LO PIC V9(9) VALUE 0.678901234.
       01  LO-1 PIC V9(9) VALUE 0.678901233.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION NUMVAL
               ("1234567890123456789012345.678901234") = HI + LO
               DISPLAY "NUMVAL OK"
           ELSE
               DISPLAY "NUMVAL WRONG".
           IF FUNCTION NUMVAL
               ("1234567890123456789012345.678901234") = HI + LO-1
               DISPLAY "NUMVAL ROUNDED".
           IF FUNCTION NUMVAL-C
               ("1,234567890123456789012345.678901234") = HI + LO
               DISPLAY "NUMVAL-C OK"
           ELSE
               DISPLAY "NUMVAL-C WRONG".
           IF FUNCTION NUMVAL-C
               ("1,234567890123456789012345.678901234") = HI + LO-1
               DISPLAY "NUMVAL-C ROUNDED".
           IF FUNCTION NUMVAL-F
               ("1234567890123456789012345.678901234E+02")
               = (HI + LO) * 100
               DISPLAY "NUMVAL-F OK"
           ELSE
               DISPLAY "NUMVAL-F WRONG".
           IF FUNCTION NUMVAL-F
               ("1234567890123456789012345.678901234E+02")
               = (HI + LO-1) * 100
               DISPLAY "NUMVAL-F ROUNDED".
           STOP RUN.
