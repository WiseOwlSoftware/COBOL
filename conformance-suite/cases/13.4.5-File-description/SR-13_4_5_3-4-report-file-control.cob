      *>--- conformance-case
      *> id: SR-13_4_5_3-4-report-file-control
      *> rules: [SR-13.4.5.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of SR-13_4_5_3-4-report-file: the entry has no
      *> RECORD CONTAINS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXC19C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT C ASSIGN TO "fxc19c.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  C REPORT IS RP.
       REPORT SECTION.
       RD  RP.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "K".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
