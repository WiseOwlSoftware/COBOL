      *>--- conformance-case
      *> id: alphanumeric-function-as-an-arithmetic-operand
      *> rules: [1985-SR-IV.4.3.8.3.3-3]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: alphanumeric-function-as-an-arithmetic-operand-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNARTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 X PIC X(3) VALUE SPACE.
       01 N PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         ADD FUNCTION UPPER-CASE(A) TO N
           DISPLAY "OK".
           STOP RUN.
