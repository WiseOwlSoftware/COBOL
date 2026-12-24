      *>--- conformance-case
      *> id: c13d-occurs-report-to-without-depending-control
      *> rules: [SR-13.18.38.3-24, 2014-SR-13.18.38.2-24,
      *>     2002-SR-13.16.36.2-21]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-report-to-without-depending: the
      *> same program with the violation removed. It compiles and
      *> prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D431C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d431.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 3 STEP 2 VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
