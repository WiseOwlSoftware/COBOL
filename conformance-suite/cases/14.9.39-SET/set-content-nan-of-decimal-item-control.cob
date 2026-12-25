      *>--- conformance-case
      *> id: set-content-nan-of-decimal-item-control
      *> rules: [SR-14.9.39.3-32, 2014-SR-14.9.35.2-32]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> The legal program of set-content-nan-of-decimal-item: E is
      *> described with a standard floating-point usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNANC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF E TO FLOAT-NOT-A-NUMBER
           DISPLAY "DONE"
           STOP RUN.
