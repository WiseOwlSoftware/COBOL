      *>--- conformance-case
      *> id: external-in-a-record-of-a-file-control
      *> rules: [SR-13.18.22.3-1, 2014-SR-13.18.22.2-1,
      *>    2002-SR-13.16.20.2-1, 1985-SR-X.4.5.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of external-in-a-record-of-a-file: the same
      *> program without the EXTERNAL clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28XG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m28xf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN".
           STOP RUN.
