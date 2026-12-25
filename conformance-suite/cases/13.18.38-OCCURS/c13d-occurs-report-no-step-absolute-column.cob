      *>--- conformance-case
      *> id: c13d-occurs-report-no-step-absolute-column
      *> rules: [SR-13.18.38.3-25, 2014-SR-13.18.38.2-25,
      *>     2002-SR-13.16.36.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-occurs-report-no-step-absolute-column-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR25 c): the STEP phrase shall be specified
      *> if the entry with OCCURS contains an absolute COLUMN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D435.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d435.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X OCCURS 3 TIMES VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
