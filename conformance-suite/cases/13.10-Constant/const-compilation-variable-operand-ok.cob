      *>--- conformance-case
      *> id: const-compilation-variable-operand-ok
      *> rules: [2002-SR-13.9.2-7, 2014-SR-13.10.2-7, SR-13.10.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of const-compilation-variable-operand:
      *> the same program with the violation removed.
       >>DEFINE CV1 AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNCVOP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT AS 3 + 1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
