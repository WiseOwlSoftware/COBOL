      *>--- conformance-case
      *> id: float-binary-32-value-near-its-largest
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-22]
      *> source-format: fixed
      *>---
      *> The control of float-binary-32-value-above-its-range: 10 to the
      *> power 38 is within the range of binary32.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FB32RNK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F USAGE FLOAT-BINARY-32 VALUE 1.0E+38.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
