      *>--- conformance-case
      *> id: page-report-footing-on-the-footing-line-control
      *> rules: [GR-13.18.39.4-2, GR-13.18.39.4-4,
      *>    2014-GR-13.18.39.3-2, 2014-GR-13.18.39.3-4,
      *>    2002-GR-13.16.37.3-2, 2002-GR-13.16.37.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of page-report-footing-on-the-footing-line: the
      *> report footing is on line 18, the line after the FOOTING line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGRFONOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PGRFONOK.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE RF.
           02  LINE 18.
               03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
