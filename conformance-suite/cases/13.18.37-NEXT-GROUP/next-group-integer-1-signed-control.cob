      *>--- conformance-case
      *> id: next-group-integer-1-signed-control
      *> rules: [2002-SR-13.16.35.2-1, 2014-SR-13.18.37.2-1,
      *>    SR-13.18.37.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of next-group-integer-1-signed: integer-1 has no
      *> sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXTSGNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d491.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  DET TYPE DE
           NEXT GROUP 20.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
