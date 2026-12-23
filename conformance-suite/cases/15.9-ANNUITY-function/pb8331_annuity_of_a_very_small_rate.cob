      *>--- conformance-case
      *> id: pb8331_annuity_of_a_very_small_rate
      *> rules: [RV-15.9.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: under native arithmetic the value is an
      *> implementor-defined approximation (§2023:15.4.1).
      *>
      *> kb/Work PB8331: ANNUITY with a rate so small that 1 + rate is 1 in
      *> 34 digits.
      *>
      *> ISO 15.9.4 RV1 b: argument-1 / (1 - (1 + argument-1) ** (-
      *> (argument-2))). For a rate r and a count n with r * n = 1 the
      *> power is 1 / e to 38 digits, so the value is r / (1 - 1 / e), and
      *> 1 / (1 - 1 / e) = 1.58197670686932642...  A divisor formed from
      *> 1 + r = 1 is zero, and the run unit ended.
      *>
      *> 1, 2 r * n = 1: the value divided by r, cut to 9 places;
      *> 3 r * n = 10 ** 6: the power is 0 and the value is r;
      *> 4 twelve periods: 1 / 12 + 13 / 24 * r = 0.08333...;
      *> 5 a rate of zero, the limit of 4: 1 / 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8331.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9.9(9).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE V = FUNCTION ANNUITY (1.0E-38 1.0E+38) * 1.0E+38.
           DISPLAY "1 " V.
           COMPUTE V = FUNCTION ANNUITY (1.0E-39 1.0E+39) * 1.0E+39.
           DISPLAY "2 " V.
           COMPUTE V ROUNDED =
               FUNCTION ANNUITY (1.0E-39 1.0E+45) * 1.0E+39.
           DISPLAY "3 " V.
           COMPUTE V = FUNCTION ANNUITY (1.0E-38 12).
           DISPLAY "4 " V.
           COMPUTE V = FUNCTION ANNUITY (0 12).
           DISPLAY "5 " V.
           STOP RUN.
