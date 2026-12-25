      *>--- conformance-case
      *> id: constant-byte-length-cycle-ok
      *> rules: [2002-SR-13.9.2-4, 2014-SR-13.10.2-4, SR-13.10.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of constant-byte-length-cycle:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLCY-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT AS BYTE-LENGTH OF W.
       01  W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
