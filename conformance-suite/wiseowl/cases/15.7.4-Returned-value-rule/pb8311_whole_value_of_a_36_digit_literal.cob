      *>--- conformance-case
      *> id: pb8311_whole_value_of_a_36_digit_literal
      *> rules: [RV-15.7.4-1, RV-15.44.4-1, RV-15.49.4-1, RV-15.59.4-1,
      *>    DOC-A.1-123]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB8311 - ABS, INTEGER and INTEGER-PART of a
      *> floating-point literal whose significand has 36 digits, the
      *> most §2023:8.3.3.3.3 rule 2 allows (31 at 2002). The value
      *> of the literal is "the algebraic product of the value of its
      *> significand and the quantity derived by raising ten to the
      *> power of the exponent" (rule 5), here an integer of 61 digits.
      *> The value of ABS is "(argument-1)" for a positive argument
      *> and "(- (argument-1))" for a negative one (§2023:15.7.4 RV1).
      *> An integer is its own greatest integer (§2023:15.44.4 RV1)
      *> and its own integer portion (§2023:15.49.4 RV1), and MAX
      *> returns the content of the greatest argument (§2023:15.59.4
      *> RV1). Native arithmetic keeps every digit (DOC-A.1-123).
      *> Each leg takes away the literal's first 31 digits; what is
      *> left is its last five digits, 23456, at 10 ** 25.
      *> A value rounded to 34 digits leaves 23500 at 10 ** 25.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8311.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R =
             1.23456789012345678901234567890123456E+60
             - 1.234567890123456789012345678901E+60.
           DISPLAY "A " R.
           COMPUTE R = FUNCTION ABS
             (1.23456789012345678901234567890123456E+60)
             - 1.234567890123456789012345678901E+60.
           DISPLAY "B " R.
           COMPUTE R = FUNCTION ABS
             (- 1.23456789012345678901234567890123456E+60)
             - 1.234567890123456789012345678901E+60.
           DISPLAY "C " R.
           COMPUTE R = FUNCTION INTEGER
             (1.23456789012345678901234567890123456E+60)
             - 1.234567890123456789012345678901E+60.
           DISPLAY "D " R.
           COMPUTE R = FUNCTION INTEGER-PART
             (1.23456789012345678901234567890123456E+60)
             - 1.234567890123456789012345678901E+60.
           DISPLAY "E " R.
           COMPUTE R = FUNCTION MAX
             (1.23456789012345678901234567890123456E+60 1)
             - 1.234567890123456789012345678901E+60.
           DISPLAY "F " R.
           STOP RUN.
