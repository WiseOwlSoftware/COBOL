      *>--- conformance-case
      *> id: pb1283-renames-level-77-item-ok
      *> rules: [SR-13.18.45.3-5, 2014-SR-13.18.45.2-5,
      *>    2002-SR-13.16.43.2-5, 1985-SR-VI.5.11.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb1283-renames-level-77-item: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2BF979216.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y.
          05 Z PIC X(2) VALUE "ZZ".
       66 X1 RENAMES Z.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
