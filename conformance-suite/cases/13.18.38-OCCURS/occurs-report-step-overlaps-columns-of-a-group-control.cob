      *>--- conformance-case
      *> id: occurs-report-step-overlaps-columns-of-a-group-control
      *> rules: [SR-13.18.38.3-26, 2014-SR-13.18.38.2-26,
      *>     2002-SR-13.16.36.2-23]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of occurs-report-step-overlaps-columns-of-a-group:
      *> the same program with STEP 4, which keeps the repetitions
      *> apart.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRSTGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ocrstgc.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE LINE PLUS 1.
           02  OCCURS 2 TIMES STEP 4.
               03  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 3 PIC XX VALUE "BB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
