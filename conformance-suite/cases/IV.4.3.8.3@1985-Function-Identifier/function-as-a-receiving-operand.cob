      *>--- conformance-case
      *> id: function-as-a-receiving-operand
      *> rules: [1985-SR-IV.4.3.8.3.3-3]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: function-as-a-receiving-operand-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNRECV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 X PIC X(3) VALUE SPACE.
       01 N PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE "xyz" TO FUNCTION UPPER-CASE(A)
           DISPLAY "OK".
           STOP RUN.
