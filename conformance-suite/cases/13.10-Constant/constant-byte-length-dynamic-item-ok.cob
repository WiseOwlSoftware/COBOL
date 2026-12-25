      *>--- conformance-case
      *> id: constant-byte-length-dynamic-item-ok
      *> rules: [2014-SR-13.10.2-12, SR-13.10.3-12]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of constant-byte-length-dynamic-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLDYN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X.
       01  K CONSTANT AS BYTE-LENGTH OF W.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
