      *>--- conformance-case
      *> id: set-content-nearest-of-edited-item-control
      *> rules: [SR-14.9.39.3-31, 2014-SR-14.9.35.2-31]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The legal program of set-content-nearest-of-edited-item: E is
      *> numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNEARC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF E TO NEAREST-TO-ZERO
           DISPLAY "DONE"
           STOP RUN.
