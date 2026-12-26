      *>--- conformance-case
      *> id: pb9769_decimal_value_of_a_native_function_85
      *> rules: [1989-RV-A.2.6.4-1, 1989-RV-A.2.40.4-1,
      *>    1985-GR-VI.6.2.3-5, 1985-GR-VI.6.2.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB9769: pb9769_decimal_value_of_a_native_function at
      *> COBOL-85, whose functions return an approximation as well and
      *> whose negative base has a real root.
      *>
      *> EXPECTED VALUES, DERIVED, each truncated at the receiver's
      *> places:
      *>   A1  0.10 / (1 - 1 / 1.10) = 1.10
      *>   A2  0.5 / (1 - 1 / 2.25) = 0.5 / (5 / 9) = 0.9
      *>   S1  0.232 * 0.232 = 0.053824, S2 the same of an expression,
      *>   S3  the same compared
      *>   P1  0.2 to the power 5 is 0.00032
      *>   P2  0.3 to the power 5 is 0.00243, and 0.3 ** 2 is 0.09
      *>   P3  1.728 * 1.728, an exponent written with a decimal place
      *>   P4  0.3 ** 2 is 0.09, and 1 / 0.3 is 3.333...
      *>   P5  the control, an irrational power: 1.41421...
      *>   P6  the fifth root of a negative number, -0.2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9769R85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RATE PIC 9V99 VALUE 0.10.
       01 HALF PIC 9V9 VALUE 0.5.
       01 N PIC 9(4) VALUE 1.
       01 SQ PIC 9V9(6) VALUE 0.053824.
       01 FIFTH-POWER PIC V9(5) VALUE .00032.
       01 FIFTH PIC V9 VALUE .2.
       01 TWO PIC 9V9 VALUE 2.0.
       01 E1 PIC 9.9.
       01 E3 PIC 9.999.
       01 E6 PIC 9.9(6).
       01 S1 PIC -9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE E1 = FUNCTION ANNUITY (RATE N).
           DISPLAY "A1 " E1.
           COMPUTE E1 = FUNCTION ANNUITY (HALF 2).
           DISPLAY "A2 " E1.
           COMPUTE E3 = FUNCTION SQRT (SQ).
           DISPLAY "S1 " E3.
           COMPUTE E3 = FUNCTION SQRT (SQ * 1).
           DISPLAY "S2 " E3.
           IF FUNCTION SQRT (SQ) = 0.232
               DISPLAY "S3 EQUAL"
           ELSE
               DISPLAY "S3 NOT EQUAL".
           COMPUTE E1 = FIFTH-POWER ** FIFTH.
           DISPLAY "P1 " E1.
           COMPUTE E3 = 0.00243 ** 0.4.
           DISPLAY "P2 " E3.
           COMPUTE E6 = 1.728 ** TWO.
           DISPLAY "P3 " E6.
           COMPUTE E3 = 0.09 ** (- 0.5).
           DISPLAY "P4 " E3.
           COMPUTE E3 = 2 ** 0.5.
           DISPLAY "P5 " E3.
           COMPUTE S1 = (- FIFTH-POWER) ** FIFTH.
           DISPLAY "P6 " S1.
           STOP RUN.
       END PROGRAM PB9769R85.
