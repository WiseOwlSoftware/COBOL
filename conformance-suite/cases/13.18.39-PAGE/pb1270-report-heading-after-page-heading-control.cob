*>--- conformance-case
*> id: pb1270-report-heading-after-page-heading-control
*> rules: [GR-13.18.39.4-4, GR-13.18.57.4-8, 2014-GR-13.18.39.3-4,
*>    2014-GR-13.18.57.3-8, 2002-GR-13.16.55.3-8,
*>    2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6, SR-13.18.35.3-6]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
      *> The control of pb1270-report-heading-after-page-heading: the report heading is on
      *> LINE 2, "the line preceding the first line of the page heading", its lower limit (§2023:13.18.57.4 GR8b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270REPORTHEADINGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270REPORTHEADINGC.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2 FIRST DETAIL 8.
       01  RH1 TYPE RH LINE 2.
           03  COLUMN 1 PIC X VALUE "R".
       01  PH1 TYPE PH LINE 3.
           03  COLUMN 1 PIC X VALUE "H".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
