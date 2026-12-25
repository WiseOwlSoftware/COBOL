      *>--- conformance-case
      *> id: nan-signaling-of-a-float-long-item-control
      *> rules: [2014-SR-8.8.4.1.3.2-7, SR-8.8.4.4.3-7]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-22]
      *> source-format: fixed
      *>---
      *> The control of
      *> nan-signaling-of-a-float-long-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNANS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F1 USAGE FLOAT-LONG VALUE 1.
       01  F2 USAGE FLOAT-BINARY-64 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF F2 IS FLOAT-NOT-A-NUMBER-SIGNALING DISPLAY "T" END-IF
           DISPLAY "DONE"
           STOP RUN.
