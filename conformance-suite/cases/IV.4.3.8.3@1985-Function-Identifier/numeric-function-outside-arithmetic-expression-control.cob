      *>--- conformance-case
      *> id: numeric-function-outside-arithmetic-expression-control
      *> rules: [1985-SR-IV.4.3.8.3.3-4]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of
      *> numeric-function-outside-arithmetic-expression:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNMOVE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 X PIC X(3) VALUE SPACE.
       01 N PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N = FUNCTION INTEGER(N)
           DISPLAY "OK".
           STOP RUN.
