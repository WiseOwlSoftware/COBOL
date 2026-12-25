      *>--- conformance-case
      *> id: reference-modifier-on-a-numeric-function
      *> rules: [1985-SR-IV.4.3.8.3.3-2, 1985-SR-IV.4.3.8.4.3-5]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: reference-modifier-on-a-numeric-function-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNRMNU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 X PIC X(3) VALUE SPACE.
       01 N PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         COMPUTE N = FUNCTION INTEGER(N) (1:1)
           DISPLAY "OK".
           STOP RUN.
