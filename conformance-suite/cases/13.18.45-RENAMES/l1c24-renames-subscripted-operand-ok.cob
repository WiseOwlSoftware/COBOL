      *>--- conformance-case
      *> id: l1c24-renames-subscripted-operand-ok
      *> rules: [SR-13.18.45.3-7, 2014-SR-13.18.45.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c24-renames-subscripted-operand: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C200645628.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 R-A PIC X(2) OCCURS 3 TIMES.
          05 R-B PIC X(2).
       66 X1 RENAMES R-B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
