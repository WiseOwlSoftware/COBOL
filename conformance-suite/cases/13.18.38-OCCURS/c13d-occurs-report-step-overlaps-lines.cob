      *>--- conformance-case
      *> id: c13d-occurs-report-step-overlaps-lines
      *> rules: [SR-13.18.38.3-26, 2014-SR-13.18.38.2-26,
      *>     2002-SR-13.16.36.2-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-occurs-report-step-overlaps-lines-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR26: integer-3 shall be sufficient to
      *> prevent the overlapping of any line of two consecutive
      *> repetitions. The repeated entries print lines 1 and 2, and
      *> the second repetition, one line down, prints line 2 again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D438.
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
<<         02  OCCURS 2 STEP 1.
               03  LINE 1.
                   04  COLUMN 1 PIC X VALUE "A".
               03  LINE 2.
                   04  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
