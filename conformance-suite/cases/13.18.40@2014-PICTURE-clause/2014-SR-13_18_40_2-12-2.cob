      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-12-2
      *> rules: [2014-SR-13.18.40.2-12, SR-13.18.40.3-15]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13r-picture-significand-legal
      *> requires: [A.3-1]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR12 (PICTURE clause). "the number of digit
      *> positions in the significand shall range from 1 through 36."
      *> 36 before the decimal point and one after it are 37. Fails if
      *> the digit positions before the point alone are counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R107.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC +9(36).9E+99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
