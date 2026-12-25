      *>--- conformance-case
      *> id: c13d-rgd-report-item-referenced
      *> rules: [SR-13.15.3-7, 2014-SR-13.15.2-7, 2002-SR-13.13.2-7,
      *>     1985-SR-XIII.3.9.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-report-item-referenced-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR7: a report group data-name shall not be
      *> referenced except in GENERATE, USE BEFORE REPORTING, as a
      *> qualifier of a sum counter, in UPON or as a SUM operand. A
      *> MOVE sends the report item RI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D458.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d458.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       01  Y PIC X.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  RI COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE RI TO Y
           DISPLAY "OK"
           STOP RUN.
