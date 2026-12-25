      *>--- conformance-case
      *> id: floating-literal-significand-without-decimal-point-control
      *> rules: [2002-SR-8.3.1.2.2.2-2, 2014-SR-8.3.1.2.2.2-2,
      *>    SR-8.3.3.3.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> floating-literal-significand-without-decimal-point:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTNOPT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE X = +1.0E2
           DISPLAY "OK"
           STOP RUN.
