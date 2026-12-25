      *>--- conformance-case
      *> id: floating-literal-exponent-with-decimal-point
      *> rules: [2002-SR-8.3.1.2.2.2-3, 2014-SR-8.3.1.2.2.2-3,
      *>    SR-8.3.3.3.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating-literal-exponent-with-decimal-point-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
<<         COMPUTE X = 1.5E1.5
           DISPLAY "OK"
           STOP RUN.
