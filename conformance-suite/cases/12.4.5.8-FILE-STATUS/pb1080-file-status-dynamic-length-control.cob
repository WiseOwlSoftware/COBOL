      *>--- conformance-case
      *> id: pb1080-file-status-dynamic-length-control
      *> rules: [SR-12.4.5.8.3-3, 2014-SR-12.4.4.7.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of pb1080-file-status-dynamic-length:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1080DLK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1080dlK.dat" FILE STATUS IS FS-1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS-1 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
