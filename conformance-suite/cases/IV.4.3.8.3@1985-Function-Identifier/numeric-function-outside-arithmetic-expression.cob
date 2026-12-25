      *>--- conformance-case
      *> id: numeric-function-outside-arithmetic-expression
      *> rules: [1985-SR-IV.4.3.8.3.3-4]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: numeric-function-outside-arithmetic-expression-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 X PIC X(3) VALUE SPACE.
       01 N PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE FUNCTION INTEGER(N) TO N
           DISPLAY "OK".
           STOP RUN.
