      *>--- conformance-case
      *> id: level-77-in-a-report-group
      *> rules: [2002-SR-13.16.31.2-4, 2014-SR-13.18.33.2-4,
      *>    SR-13.18.33.3-4, 1985-SR-XIII.3.14.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: level-77-in-a-report-group-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.33.3 SR4 (§2002:13.16.31.2 SR4): a report group description
      *> entry subordinate to an RD entry has a level-number 1 through 49.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLVL77.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rplvl77.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1.
       01  DET-A TYPE DE LINE PLUS 1.
<<     77  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
