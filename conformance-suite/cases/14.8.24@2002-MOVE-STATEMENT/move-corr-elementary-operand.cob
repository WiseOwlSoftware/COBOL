      *>--- conformance-case
      *> id: move-corr-elementary-operand
      *> rules: [2002-SR-14.8.24.2-10, 2014-SR-14.9.24.2-12,
      *>    SR-14.9.25.3-12, 1985-SR-VI.6.19.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: move-corr-elementary-operand-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVCEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A1 PIC X.
       01 G2.
          05 A1 PIC X.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE CORRESPONDING G1 TO E.
           DISPLAY "DONE".
           STOP RUN.
