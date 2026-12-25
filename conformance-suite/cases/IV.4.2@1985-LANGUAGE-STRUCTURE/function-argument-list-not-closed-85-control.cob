      *>--- conformance-case
      *> id: function-argument-list-not-closed-85-control
      *> rules: [1985-SR-IV.4.2.1-4]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of function-argument-list-not-closed-85: the same
      *> program with the right parenthesis. 12.5 reversed is 5.21.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FARGNCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4) VALUE "12.5".
       01  S PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION REVERSE (X) TO S.
           DISPLAY S.
           STOP RUN.
