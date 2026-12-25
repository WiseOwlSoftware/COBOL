      *>--- conformance-case
      *> id: c13d-occurs-report-step-overlaps-lines-control
      *> rules: [SR-13.18.38.3-26, 2014-SR-13.18.38.2-26,
      *>     2002-SR-13.16.36.2-23]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-report-step-overlaps-lines: the
      *> same program with the violation removed. It compiles and
      *> prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D438C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d438.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  OCCURS 2 STEP 2.
               03  LINE 1.
                   04  COLUMN 1 PIC X VALUE "A".
               03  LINE 2.
                   04  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
