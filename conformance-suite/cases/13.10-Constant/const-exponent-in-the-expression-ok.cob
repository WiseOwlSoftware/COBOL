      *>--- conformance-case
      *> id: const-exponent-in-the-expression-ok
      *> rules: [2002-SR-13.9.2-7, 2014-SR-13.10.2-7, SR-13.10.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of const-exponent-in-the-expression:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNEXPO-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT AS 2 * 3.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
