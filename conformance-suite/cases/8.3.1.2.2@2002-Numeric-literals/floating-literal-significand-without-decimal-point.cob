      *>--- conformance-case
      *> id: floating-literal-significand-without-decimal-point
      *> rules: [2002-SR-8.3.1.2.2.2-2, 2014-SR-8.3.1.2.2.2-2,
      *>    SR-8.3.3.3.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating-literal-significand-without-decimal-point-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTNOPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
<<         COMPUTE X = +1E2
           DISPLAY "OK"
           STOP RUN.
