      *>--- conformance-case
      *> id: c13r-picture-significand-37-flagged
      *> rules: [2014-SR-13.18.40.2-12, SR-13.18.40.3-15]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13r-picture-significand-legal
      *> requires: [A.3-1]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR15 "For floating-point data items of category
      *> numeric-edited, the number of digit positions in the significand
      *> shall range from 1 through 36."
      *> The significand has 37 digit positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSG37.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  F1 PIC +9(37)E+99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
