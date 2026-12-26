      *>--- conformance-case
      *> id: pb9769_decimal_value_of_a_native_function
      *> rules: [RV-15.4.1-p5, RV-15.9.4-1, RV-15.84.4-4,
      *>    GR-8.8.1.3-p1, DOC-A.1-123]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB9769. The value of a function under native
      *> arithmetic is "an implementor-defined approximation of the
      *> value of that expression" (ISO 15.4.1). WiseOwl COBOL's is
      *> the binary64 nearest that value where the arguments are exact
      *> and the value can be a decimal number, for ANNUITY, SQRT,
      *> EXP10 and the operator ** alike (docs/conformance
      *> DOC-A.1-92b), so a receiver that truncates holds the value.
      *> The binary64 below 1.1 stores 1.0, and the one below 0.232
      *> stores 0.231.
      *>
      *> EXPECTED VALUES, DERIVED, each truncated at the receiver's
      *> places:
      *>   A1  0.10 / (1 - 1 / 1.10) = 1.10
      *>   A2  0.5 / (1 - 1 / 2.25) = 0.5 / (5 / 9) = 0.9
      *>   A3  A1 as the sending operand of a MOVE
      *>   S1  0.232 * 0.232 = 0.053824, S2 the same of an expression,
      *>   S3  the same compared
      *>   P1  0.2 to the power 5 is 0.00032
      *>   P2  0.3 to the power 5 is 0.00243, and 0.3 ** 2 is 0.09
      *>   P3  1.728 * 1.728, an exponent written with a decimal place
      *>   P4  0.3 ** 2 is 0.09, and 1 / 0.3 is 3.333...
      *>   P5  the control, an irrational power: 1.41421...
      *>   T1  10 to the power 23, a 1 and 23 zeros
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9769.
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
       01 BIG-E PIC 9(24).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE E1 = FUNCTION ANNUITY (RATE N).
           DISPLAY "A1 " E1.
           COMPUTE E1 = FUNCTION ANNUITY (HALF 2).
           DISPLAY "A2 " E1.
           MOVE FUNCTION ANNUITY (0.1 1) TO E1.
           DISPLAY "A3 " E1.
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
           COMPUTE BIG-E = FUNCTION EXP10 (23).
           DISPLAY "T1 " BIG-E.
           STOP RUN.
       END PROGRAM PB9769.
