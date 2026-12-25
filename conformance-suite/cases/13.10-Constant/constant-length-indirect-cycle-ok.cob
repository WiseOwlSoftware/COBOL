      *>--- conformance-case
      *> id: constant-length-indirect-cycle-ok
      *> rules: [2002-SR-13.9.2-4, 2014-SR-13.10.2-4, SR-13.10.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of constant-length-indirect-cycle:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONLICY-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT AS LENGTH OF W.
       01  J CONSTANT AS K + 1.
       01  W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
