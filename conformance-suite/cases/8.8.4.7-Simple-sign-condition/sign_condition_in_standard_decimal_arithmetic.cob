      *>--- conformance-case
      *> id: sign_condition_in_standard_decimal_arithmetic
      *> rules: [GR-8.8.4.7.4-1, 2014-GR-8.8.4.1.6.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.7.4 GR1 (§2014:8.8.4.1.6.3 GR1):
      *> arithmetic-expression-1 "is evaluated according to the rules
      *> of arithmetic in effect". Standard-decimal arithmetic gives
      *> each result as the 128-bit decimal format would, with 34
      *> digits. SMALL is 10 to the power -31. ONE + SMALL has 32
      *> digits and is exact, so the first expression is SMALL and is
      *> positive. LARGE is 10 to the power 10: LARGE + SMALL has 42
      *> digits and is rounded to LARGE, so the second expression is
      *> zero. Fails if the expression of a sign condition is evaluated
      *> in binary floating point, where the first is zero, or with
      *> exact numbers, where the second is positive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ONE   PIC 9 VALUE 1.
       01  LARGE PIC 9(11) VALUE 10000000000.
       01  SMALL PIC V9(31)
           VALUE .0000000000000000000000000000001.
       PROCEDURE DIVISION.
       M-P.
           IF (ONE + SMALL) - ONE IS POSITIVE
               DISPLAY "32 DIGITS POSITIVE"
           ELSE
               DISPLAY "32 DIGITS NOT POSITIVE"
           END-IF
           IF (ONE + SMALL) - ONE IS ZERO
               DISPLAY "32 DIGITS ZERO"
           ELSE
               DISPLAY "32 DIGITS NOT ZERO"
           END-IF
           IF (LARGE + SMALL) - LARGE IS POSITIVE
               DISPLAY "42 DIGITS POSITIVE"
           ELSE
               DISPLAY "42 DIGITS NOT POSITIVE"
           END-IF
           IF (LARGE + SMALL) - LARGE IS ZERO
               DISPLAY "42 DIGITS ZERO"
           ELSE
               DISPLAY "42 DIGITS NOT ZERO"
           END-IF
           STOP RUN.
