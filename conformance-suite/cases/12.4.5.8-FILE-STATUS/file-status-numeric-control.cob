      *>--- conformance-case
      *> id: file-status-numeric-control
      *> rules: [SR-12.4.5.8.3-2, 2014-SR-12.4.4.7.2-2,
      *>    2002-SR-12.3.4.7.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of file-status-numeric:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420FSNK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420fsn.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
