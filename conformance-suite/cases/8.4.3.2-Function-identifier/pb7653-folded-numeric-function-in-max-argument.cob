      *>--- conformance-case
      *> id: pb7653-folded-numeric-function-in-max-argument
      *> rules: [SR-8.4.3.2.3-11, RV-15.59.1-T1.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.3 SR11 reads a numeric function's value as no
      *> integer, whatever a particular reference yields. The argument
      *> of MAX below is an arithmetic expression over the numeric
      *> function HIGHEST-ALGEBRAIC (E) (§2023:15.43 Table 1 row 1), so
      *> it is not shown to be always an integer (§2023:15.3 AR6), MAX
      *> takes its numeric row (§2023:15.6 Table 21), and FACTORIAL's
      *> argument-1, which shall be an integer, is a numeric function:
      *> refused at 2002, 2014 and 2023, exactly as the same expression
      *> over FUNCTION SQRT (4) is. The verdict does not depend on
      *> whether the compiler folds HIGHEST-ALGEBRAIC to its value 99
      *> at translation (kb/Work PB7653).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7653X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC Z9.
       01 R PIC 9(6).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION MAX
             (FUNCTION HIGHEST-ALGEBRAIC (E) - 90))
           DISPLAY R
           STOP RUN.
