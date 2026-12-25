      *>--- conformance-case
      *> id: standard-deviation-alphanumeric-later-argument
      *> rules: [1985-SR-IV.4.3.8.3.3-1, AR-15.86.3-1,
      *>    2014-AR-15.80.2-1, 2002-AR-15.70.2-1, 1989-AR-A.2.41.3-1]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "The argument rule states the number, class,
      *>    category or type of an argument, and SR8 of the
      *>    function-identifier sends to it"}
      *> control: numeric_arguments_of_the_numeric_functions
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §2023:15.86.3 AR1: "Argument-1 shall be of class numeric."
      *> The format of STANDARD-DEVIATION repeats argument-1, so
      *> the rule holds for each argument that is written. The first is
      *> numeric and the second, X1, is of class alphanumeric, although
      *> it holds a digit. A compiler that looks at the first argument
      *> alone accepts it.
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
<<             FUNCTION STANDARD-DEVIATION (3 X1)
           DISPLAY "STANDARD-DEVIATION " E
           COMPUTE E ROUNDED = FUNCTION TAN (N1)
           DISPLAY "TAN                " E
           COMPUTE E ROUNDED = FUNCTION VARIANCE (N1 3)
           DISPLAY "VARIANCE           " E
           IF FUNCTION RANDOM (N1) < 1 MOVE 1 TO E END-IF
           DISPLAY "RANDOM             " E
           STOP RUN.
