      *>--- conformance-case
      *> id: const-figurative-arithmetic-operand-ok
      *> rules: [2002-SR-13.9.2-6, 2014-SR-13.10.2-6, SR-13.10.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of const-figurative-arithmetic-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNFIGOP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT AS 0 + 1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
