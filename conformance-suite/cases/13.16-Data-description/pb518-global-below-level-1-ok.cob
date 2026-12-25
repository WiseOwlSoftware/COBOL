      *>--- conformance-case
      *> id: pb518-global-below-level-1-ok
      *> rules: [2002-SR-13.14.2-6, 2014-SR-13.16.2-6, SR-13.16.3-6,
      *>    SR-13.18.27.3-1, 2014-SR-13.18.27.2-1,
      *>    1985-SR-X.4.3.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb518-global-below-level-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB518GBL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  H PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY H
           STOP RUN.
