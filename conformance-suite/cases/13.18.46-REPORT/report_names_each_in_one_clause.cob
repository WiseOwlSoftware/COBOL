      *>--- conformance-case
      *> id: report_names_each_in_one_clause
      *> rules: [SR-13.18.46.3-2, 2014-SR-13.18.46.2-2,
      *>    2002-SR-13.16.44.2-2, 1985-SR-XIII.3.3.3-2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of report-name-again-in-a-later-place: P1 has a
      *> report of its own, R3, and each of the three names is in one
      *> REPORT clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTWOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "reptwo1.prt".
           SELECT P2 ASSIGN TO "reptwo2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R3.
       FD  P2 REPORTS ARE R2 R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       RD  R2.
       01  D2 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       RD  R3.
       01  D3 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
