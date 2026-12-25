      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-12
      *> rules: [2014-SR-13.18.40.2-12, SR-13.18.40.3-15]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_40_2-12-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR15 (§2014:13.18.40.2 SR12): "For
      *> floating-point data items of category numeric-edited, the
      *> number of digit positions in the significand shall range from 1
      *> through 36." The significand of the marked character-string is
      *> the + alone. A compiler that checks the upper limit only takes
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R128.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC +E+99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
