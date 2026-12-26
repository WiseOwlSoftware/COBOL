      *>--- conformance-case
      *> id: level-77-in-a-report-group-ok
      *> rules: [2002-SR-13.16.31.2-4, 2014-SR-13.18.33.2-4,
      *>    SR-13.18.33.3-4, 1985-SR-XIII.3.14.3-2, SR-13.15.3-3,
      *>    2002-FMT-13.16.31.1, 2014-FMT-13.18.33.1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of level-77-in-a-report-group:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLVL77-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RPLVL77-C.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
