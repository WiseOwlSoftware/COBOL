      *>--- conformance-case
      *> id: c13d-report-file-open-input-control
      *> rules: [SR-13.18.46.3-3, 2014-SR-13.18.46.2-3,
      *>     2002-SR-13.16.44.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-report-file-open-input: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D533C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d533.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           CLOSE PRT
           DISPLAY "OK"
           STOP RUN.
