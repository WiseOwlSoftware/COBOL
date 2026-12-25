      *>--- conformance-case
      *> id: c13d-occurs-report-no-step-over-absolute-line-control
      *> rules: [SR-13.18.38.3-25, 2014-SR-13.18.38.2-25,
      *>     2002-SR-13.16.36.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-report-no-step-over-absolute-line:
      *> the same program with the violation removed. It compiles and
      *> prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D434C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d434.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  OCCURS 3 TIMES STEP 2.
               03  LINE 5.
                   04  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
