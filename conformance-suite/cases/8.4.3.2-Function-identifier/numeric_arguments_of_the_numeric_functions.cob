      *>--- conformance-case
      *> id: numeric_arguments_of_the_numeric_functions
      *> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8,
      *>    2002-SR-8.4.2.2.2-6, 1985-SR-IV.4.3.8.3.3-1, AR-15.8.3-1,
      *>    2014-AR-15.8.2-1, 2002-AR-15.7.2-1, AR-15.9.3-1,
      *>    2014-AR-15.9.2-1, 2002-AR-15.8.2-1, AR-15.10.3-1,
      *>    2014-AR-15.10.2-1, 2002-AR-15.9.2-1, AR-15.11.3-1,
      *>    2014-AR-15.11.2-1, 2002-AR-15.10.2-1, AR-15.20.3-1,
      *>    2014-AR-15.17.2-1, 2002-AR-15.15.2-1, AR-15.44.3-1,
      *>    2014-AR-15.40.2-1, 2002-AR-15.34.2-1, AR-15.49.3-1,
      *>    2014-AR-15.45.2-1, 2002-AR-15.38.2-1, AR-15.55.3-1,
      *>    2014-AR-15.51.2-1, 2002-AR-15.43.2-1, AR-15.56.3-1,
      *>    2014-AR-15.52.2-1, 2002-AR-15.44.2-1, AR-15.60.3-1,
      *>    2014-AR-15.56.2-1, 2002-AR-15.48.2-1, AR-15.61.3-1,
      *>    2014-AR-15.57.2-1, 2002-AR-15.49.2-1, AR-15.62.3-1,
      *>    2014-AR-15.58.2-1, 2002-AR-15.50.2-1, AR-15.76.3-1,
      *>    2014-AR-15.71.2-1, 2002-AR-15.63.2-1, AR-15.77.3-1,
      *>    2014-AR-15.72.2-1, 2002-AR-15.64.2-1, AR-15.74.3-1,
      *>    2014-AR-15.69.2-1, 2002-AR-15.61.2-1, AR-15.82.3-1,
      *>    2014-AR-15.77.2-1, 2002-AR-15.67.2-1, AR-15.84.3-1,
      *>    2014-AR-15.78.2-1, 2002-AR-15.68.2-1, AR-15.86.3-1,
      *>    2014-AR-15.80.2-1, 2002-AR-15.70.2-1, AR-15.89.3-1,
      *>    2014-AR-15.82.2-1, 2002-AR-15.72.2-1, AR-15.98.3-1,
      *>    2014-AR-15.91.2-1, 2002-AR-15.79.2-1, AR-15.75.3-1,
      *>    2014-AR-15.70.2-1, 2002-AR-15.62.2-1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of acos-alphanumeric-argument and the other
      *> tests that name it: each function has an argument of the
      *> number, class, category and type that its definition asks
      *> for (§1985:IV.4.3.8.3.3 SR1, §2023:8.4.3.2.3 SR8). The
      *> flagged tests replace the argument in one statement each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMERICA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9 VALUE 1.
       01 X1 PIC X VALUE "1".
       01 E PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE E ROUNDED = FUNCTION ACOS (N1)
           DISPLAY "ACOS               " E
           COMPUTE E ROUNDED = FUNCTION ANNUITY (N1 2)
           DISPLAY "ANNUITY            " E
           COMPUTE E ROUNDED = FUNCTION ASIN (N1)
           DISPLAY "ASIN               " E
           COMPUTE E ROUNDED = FUNCTION ATAN (N1)
           DISPLAY "ATAN               " E
           COMPUTE E ROUNDED = FUNCTION COS (N1)
           DISPLAY "COS                " E
           COMPUTE E ROUNDED = FUNCTION INTEGER (N1)
           DISPLAY "INTEGER            " E
           COMPUTE E ROUNDED = FUNCTION INTEGER-PART (N1)
           DISPLAY "INTEGER-PART       " E
           COMPUTE E ROUNDED = FUNCTION LOG (N1)
           DISPLAY "LOG                " E
           COMPUTE E ROUNDED = FUNCTION LOG10 (N1)
           DISPLAY "LOG10              " E
           COMPUTE E ROUNDED = FUNCTION MEAN (N1 3)
           DISPLAY "MEAN               " E
           COMPUTE E ROUNDED = FUNCTION MEDIAN (N1 3)
           DISPLAY "MEDIAN             " E
           COMPUTE E ROUNDED = FUNCTION MIDRANGE (N1 3)
           DISPLAY "MIDRANGE           " E
           COMPUTE E ROUNDED = FUNCTION RANGE (N1 3)
           DISPLAY "RANGE              " E
           COMPUTE E ROUNDED = FUNCTION REM (N1 3)
           DISPLAY "REM                " E
           COMPUTE E ROUNDED = FUNCTION PRESENT-VALUE (N1 3)
           DISPLAY "PRESENT-VALUE      " E
           COMPUTE E ROUNDED = FUNCTION SIN (N1)
           DISPLAY "SIN                " E
           COMPUTE E ROUNDED = FUNCTION SQRT (N1)
           DISPLAY "SQRT               " E
           COMPUTE E ROUNDED =
               FUNCTION STANDARD-DEVIATION (N1 3)
           DISPLAY "STANDARD-DEVIATION " E
           COMPUTE E ROUNDED = FUNCTION TAN (N1)
           DISPLAY "TAN                " E
           COMPUTE E ROUNDED = FUNCTION VARIANCE (N1 3)
           DISPLAY "VARIANCE           " E
           IF FUNCTION RANDOM (N1) < 1 MOVE 1 TO E END-IF
           DISPLAY "RANDOM             " E
           STOP RUN.
