      *>--- conformance-case
      *> id: c13d-rgd-justified-without-column-control
      *> rules: [SR-13.15.3-15, 2014-SR-13.15.2-15]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-rgd-justified-without-column: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D468C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d468.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  X PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X SOURCE X JUSTIFIED.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
