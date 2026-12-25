      *>--- conformance-case
      *> id: move-corr-elementary-operand-control
      *> rules: [2002-SR-14.8.24.2-10, 2014-SR-14.9.24.2-12,
      *>    SR-14.9.25.3-12, 1985-SR-VI.6.19.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-corr-elementary-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVCEL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A1 PIC X.
       01 G2.
          05 A1 PIC X.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY "DONE".
           STOP RUN.
