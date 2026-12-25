      *>--- conformance-case
      *> id: present-value-alphanumeric-later-argument
      *> rules: [1985-SR-IV.4.3.8.3.3-1, AR-15.74.3-1,
      *>    2014-AR-15.69.2-1, 2002-AR-15.61.2-1, 1989-AR-A.2.34.3-1]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "The argument rule states the number, class,
      *>    category or type of an argument, and SR8 of the
      *>    function-identifier sends to it"}
      *> control: numeric_arguments_of_the_numeric_functions
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.34.3 AR1: "Argument-1 and argument-2 must be of the
      *> class numeric." The format of PRESENT-VALUE repeats
      *> argument-2. Argument-1 and the first argument-2 are numeric;
      *> X1, the second argument-2, is of class alphanumeric, although
      *> it holds a digit (§2023:15.74.3 AR1 is the same rule). A
      *> compiler that looks at the first two arguments alone accepts
      *> it.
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
<<         COMPUTE E ROUNDED = FUNCTION PRESENT-VALUE (N1 3 X1)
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
