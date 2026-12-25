      *>--- conformance-case
      *> id: c13r-picture-significand-legal
      *> rules: [2014-SR-13.18.40.2-12, SR-13.18.40.3-15]
      *> accept: {from: 2014}
      *> requires: [A.3-1]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the significand rule whose violation
      *> is the flagged test c13r-picture-significand-37-flagged: that
      *> test is this program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSGL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F1 PIC +9(36)E+99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
