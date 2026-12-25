      *>--- conformance-case
      *> id: standard_decimal_holds_every_decimal128_value
      *> rules: [GR-8.8.1.5.2-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.5.2: every value of the 128-bit basic decimal
      *> format is represented exactly in a standard-decimal
      *> intermediate data item. The largest is 34 digits 9 times
      *> 10**6111, the smallest that is not zero is 10**-6176 (NOTE
      *> 2).
      *> T is 10**30. A power of 4 is the product of two squares and
      *> a power of 3 is (x * x) * x (§2023:8.8.1.5.4 (2)), so each
      *> product below is exact. T ** 4 ** 4 ** 4 ** 3 is 10**5760
      *> and T ** 4 ** 3 is 10**360.
      *> LARGE: 34 digits 9, times 10**6111 = 10**(5760 + 330 + 21),
      *> and divided by it again, is the same 34 digits 9.
      *> SMALL: 1 / 10**5760 / 10**360 / 10**30 / 10**26 is
      *> 10**-6176; times the same powers it is 1.
      *> DIGITS: the 34 digits 9 less the same number that ends in 8
      *> is 1.
      *> Fails if the exponent has a smaller range: the size error is
      *> reported, or the result is zero; or if fewer digits are
      *> held.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDRANGE.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC 9(31) VALUE 1000000000000000000000000000000.
       01  N PIC 9(31) VALUE 9999999999999999999999999999999.
       01  P21 PIC 9(31) VALUE 1000000000000000000000.
       01  P26 PIC 9(31) VALUE 100000000000000000000000000.
       01  R PIC Z9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R =
               (N * 1000 + 999) * (T ** 4 ** 4 ** 4 ** 3)
               * (T ** 4 ** 3 / T) * P21
               / P21 / (T ** 4 ** 3 / T) / (T ** 4 ** 4 ** 4 ** 3)
               - (N * 1000 + 998)
               ON SIZE ERROR DISPLAY "LARGE SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "LARGE " R
           END-COMPUTE
           COMPUTE R =
               1 / (T ** 4 ** 4 ** 4 ** 3) / (T ** 4 ** 3) / T
               / P26 * P26
               * T * (T ** 4 ** 3) * (T ** 4 ** 4 ** 4 ** 3)
               ON SIZE ERROR DISPLAY "SMALL SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "SMALL " R
           END-COMPUTE
           COMPUTE R = (N * 1000 + 999) - (N * 1000 + 998)
               ON SIZE ERROR DISPLAY "DIGITS SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "DIGITS " R
           END-COMPUTE
           STOP RUN.
