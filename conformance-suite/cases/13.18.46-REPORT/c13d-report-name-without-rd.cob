      *>--- conformance-case
      *> id: c13d-report-name-without-rd
      *> rules: [SR-13.18.46.3-1, 2014-SR-13.18.46.2-1,
      *>     2002-SR-13.16.44.2-1, 1985-SR-XIII.3.3.3-1, 1985-SR-IV.6.3.2.1-p2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-report-name-without-rd-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.46.3 SR1: each report-name-1 shall be the subject
      *> of a report description entry in the report section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D531.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d531.prt".
       DATA DIVISION.
       FILE SECTION.
<<     FD  PRT REPORTS ARE R1 R2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
