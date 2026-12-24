      *>--- conformance-case
      *> id: pb1283-renames-occurs-operand-ok
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3,
      *>    2002-SR-13.16.43.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      * The control of pb1283-renames-occurs-operand: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2B155C231.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X VALUE "A".
       66 X1 RENAMES A.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
