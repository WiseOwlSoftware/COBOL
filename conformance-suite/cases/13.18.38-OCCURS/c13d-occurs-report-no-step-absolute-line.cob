      *>--- conformance-case
      *> id: c13d-occurs-report-no-step-absolute-line
      *> rules: [SR-13.18.38.3-25, 2014-SR-13.18.38.2-25,
      *>     2002-SR-13.16.36.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-occurs-report-no-step-absolute-line-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR25 a): the STEP phrase shall be specified
      *> if the entry with OCCURS contains an absolute LINE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D433.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d433.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
<<         02  LINE 5 OCCURS 3 TIMES.
               03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
