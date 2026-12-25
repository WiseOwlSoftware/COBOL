      *>--- conformance-case
      *> id: c13d-rgd-condition-report-item-control
      *> rules: [SR-13.15.3-16, 2014-SR-13.15.2-16,
      *>     2002-SR-13.13.2-16]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-rgd-condition-report-item: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D466C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d466.prt".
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
               03  RI COLUMN 1 PIC X VALUE "A".
               03  COLUMN 3 PIC X VALUE "B"
                       PRESENT WHEN N > 0.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
