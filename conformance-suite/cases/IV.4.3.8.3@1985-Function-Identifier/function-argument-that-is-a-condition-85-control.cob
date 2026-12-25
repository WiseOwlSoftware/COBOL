      *>--- conformance-case
      *> id: function-argument-that-is-a-condition-85-control
      *> rules: [1985-SR-IV.4.3.8.3.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of
      *> function-argument-that-is-a-condition-85:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNCOND-C.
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
