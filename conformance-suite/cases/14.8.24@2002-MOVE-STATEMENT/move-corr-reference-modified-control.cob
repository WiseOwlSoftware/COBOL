      *>--- conformance-case
      *> id: move-corr-reference-modified-control
      *> rules: [2002-SR-14.8.24.2-10, 2014-SR-14.9.24.2-12,
      *>    SR-14.9.25.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-corr-reference-modified:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVCRM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A1 PIC X.
       01 G2.
          05 A1 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY "DONE".
           STOP RUN.
