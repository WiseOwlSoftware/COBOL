      *>--- conformance-case
      *> id: pb1283-renames-level-01-record-ok
      *> rules: [SR-13.18.45.3-5, 2014-SR-13.18.45.2-5,
      *>    2002-SR-13.16.43.2-5, 1985-SR-VI.5.11.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb1283-renames-level-01-record: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C238A040AB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "AB".
       66 X1 RENAMES A.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
