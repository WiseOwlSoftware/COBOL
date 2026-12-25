      *>--- conformance-case
      *> id: c13d-rgd-condition-line-counter
      *> rules: [SR-13.15.3-16, 2014-SR-13.15.2-16,
      *>     2002-SR-13.13.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-rgd-condition-line-counter-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR16: condition-1 shall not reference a sum
      *> counter, LINE-COUNTER, PAGE-COUNTER or another report section
      *> data item. PRESENT WHEN reads LINE-COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D465.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d465.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A"
<<                     PRESENT WHEN LINE-COUNTER > 0.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
