      *>--- conformance-case
      *> id: constant-indirect-cycle-ok
      *> rules: [2002-SR-13.9.2-5, 2014-SR-13.10.2-5, SR-13.10.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of constant-indirect-cycle:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONINCY-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  J CONSTANT AS K + 1.
       01  K CONSTANT AS 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
