      *>--- conformance-case
      *> id: pb7693-file-status-based-control
      *> rules: [SR-12.4.5.8.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of pb7693-file-status-based:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7693RFK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb7693rfK.dat" FILE STATUS IS FS-1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS-G.
          05 FILLER PIC X.
          05 FS-1 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
