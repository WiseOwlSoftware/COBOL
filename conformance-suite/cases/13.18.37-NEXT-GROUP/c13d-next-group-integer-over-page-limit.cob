      *>--- conformance-case
      *> id: c13d-next-group-integer-over-page-limit
      *> rules: [SR-13.18.37.3-1, 2014-SR-13.18.37.2-1,
      *>     2002-SR-13.16.35.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-next-group-integer-over-page-limit-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR1: integer-1 shall not exceed the page
      *> limit, here 30 lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D467.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d467.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  F TYPE PF
<<         NEXT GROUP 31.
           02  LINE 25 COLUMN 1 PIC X VALUE "F".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
