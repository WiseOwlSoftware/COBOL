      *>--- conformance-case
      *> id: pb7726-constant-record-below-level-1-ok
      *> rules: [2014-SR-13.16.2-6, SR-13.16.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of pb7726-constant-record-below-level-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 K.
             10 A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
