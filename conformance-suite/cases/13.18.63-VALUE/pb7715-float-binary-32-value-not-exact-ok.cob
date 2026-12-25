      *>--- conformance-case
      *> id: pb7715-float-binary-32-value-not-exact-ok
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-22]
      *> source-format: fixed
      *>---
      *> The control of pb7715-float-binary-32-value-not-exact:
      *> 16777216 is 2**24, which binary32 holds exactly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VP3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-32 VALUE 16777216.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
