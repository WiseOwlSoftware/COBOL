      *>--- conformance-case
      *> id: suite14_function_argument_nearest_away
      *> rules: [2014-GR-8.8.1.3.1.3.1-2]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.1 GR2: under INTERMEDIATE ROUNDING IS
      *> NEAREST-AWAY-FROM-ZERO a standard intermediate data item is
      *> rounded to 31 digits "When a standard intermediate data item
      *> is the argument of a function and there is no equivalent
      *> arithmetic expression defined for the rules of the function".
      *> A + .5 has 32 digits and is midway between two values of 31.
      *> The one farther from zero ends in 3: 2.5 becomes 3, where the
      *> unrounded argument of INTEGER would give 2, and -2.5 becomes
      *> -3.
      *> INTEGER has no equivalent arithmetic expression, so its
      *> argument is rounded to 31 digits. ABS has one (§2014:15.7), so
      *> its argument keeps the 32 digits of 1 / K * K, 32 nines; the
      *> difference from 31 nines is 9 units of the 32nd digit. A
      *> rounded argument would give 10.
      *> No function of §2014:15 has a rule that asks for another
      *> rounding of its argument, so that exception of GR2 has no
      *> case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBF48C17.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  R PIC S9(31).
       01  E PIC -9(31).
       01  K PIC 9 VALUE 3.
       01  M PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION INTEGER (A + .5)
           MOVE R TO E
           DISPLAY "INTEGER " E
           COMPUTE R = FUNCTION INTEGER (0 - (A + .5))
           MOVE R TO E
           DISPLAY "INTEGER " E
           COMPUTE R = FUNCTION INTEGER (1 / K * K)
           MOVE R TO E
           DISPLAY "INTEGER " E
           COMPUTE M = (FUNCTION ABS (1 / K * K)
               - .9999999999999999999999999999999) * 10 ** 32
           DISPLAY "ABS " M
           STOP RUN.
