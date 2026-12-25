      *>--- conformance-case
      *> id: pb7726-constant-record-redefines-ok
      *> rules: [2014-SR-13.16.2-3, SR-13.16.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of pb7726-constant-record-redefines:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X.
       01 K REDEFINES B.
          05 A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
