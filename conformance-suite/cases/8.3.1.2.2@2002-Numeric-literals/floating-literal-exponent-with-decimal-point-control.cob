      *>--- conformance-case
      *> id: floating-literal-exponent-with-decimal-point-control
      *> rules: [2002-SR-8.3.1.2.2.2-3, 2014-SR-8.3.1.2.2.2-3,
      *>    SR-8.3.3.3.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> floating-literal-exponent-with-decimal-point:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPPT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE X = 1.5E1
           DISPLAY "OK"
           STOP RUN.
