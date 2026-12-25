      *>--- conformance-case
      *> id: pb1283-renames-occurs-ancestor-ok
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3,
      *>    2002-SR-13.16.43.2-3, 1985-SR-VI.5.11.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb1283-renames-occurs-ancestor: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2ACF0F8EF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T.
             10 A PIC X VALUE "A".
       66 X1 RENAMES A.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
