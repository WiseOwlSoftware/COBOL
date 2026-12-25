      *>--- conformance-case
      *> id: constant-literal-of-itself-ok
      *> rules: [2002-SR-13.9.2-5, 2014-SR-13.10.2-5, SR-13.10.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of constant-literal-of-itself: literal-1 is made
      *> of two literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ACLI1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT AS "A" & "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
