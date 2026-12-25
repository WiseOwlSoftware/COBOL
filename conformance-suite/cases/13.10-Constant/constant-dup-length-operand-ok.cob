      *>--- conformance-case
      *> id: constant-dup-length-operand-ok
      *> rules: [2002-SR-13.9.2-9, 2014-SR-13.10.2-9, SR-13.10.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of constant-dup-length-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDUPLE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3).
       01  B PIC X(3).
       01  K CONSTANT AS LENGTH OF A.
       01  K CONSTANT AS LENGTH OF A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
