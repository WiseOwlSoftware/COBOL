      *>--- conformance-case
      *> id: second-report-first-entry-not-level-1-control
      *> rules: [SR-13.15.3-4, 2014-SR-13.15.2-4,
      *>    2002-SR-13.13.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of second-report-first-entry-not-level-1: the
      *> level 02 entry stands below the level 1 entry of the second
      *> report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGDSECK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "rgdsec1.prt".
           SELECT PRT2 ASSIGN TO "rgdsec2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET1 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       RD  R2 PAGE LIMIT 30 LINES.
       01  DET2 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
