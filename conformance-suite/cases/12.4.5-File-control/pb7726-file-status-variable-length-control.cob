      *>--- conformance-case
      *> id: pb7726-file-status-variable-length-control
      *> rules: [SR-12.4.5.8.3-3, 2014-SR-12.4.4.7.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of pb7726-file-status-variable-length:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CEK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7726ceK.dat"
               FILE STATUS IS G.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
