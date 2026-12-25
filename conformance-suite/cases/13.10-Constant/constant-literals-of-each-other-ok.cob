      *>--- conformance-case
      *> id: constant-literals-of-each-other-ok
      *> rules: [2002-SR-13.9.2-5, 2014-SR-13.10.2-5, SR-13.10.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of constant-literals-of-each-other: literal-1 of
      *> K2 is made of two literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BCE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K1 CONSTANT AS "A" & K2.
       01  K2 CONSTANT AS "B" & "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
