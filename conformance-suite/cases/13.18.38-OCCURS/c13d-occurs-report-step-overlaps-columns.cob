      *>--- conformance-case
      *> id: c13d-occurs-report-step-overlaps-columns
      *> rules: [SR-13.18.38.3-26, 2014-SR-13.18.38.2-26,
      *>     2002-SR-13.16.36.2-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-occurs-report-step-overlaps-columns-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR26: integer-3 shall be sufficient to
      *> prevent two consecutive repetitions from overlapping. A
      *> three-character item repeated 2 columns apart overlaps
      *> itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D437.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d437.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X(3) OCCURS 2 STEP 2 VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
