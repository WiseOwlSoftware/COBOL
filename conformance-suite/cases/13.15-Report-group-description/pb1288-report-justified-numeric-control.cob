*>--- conformance-case
*> id: pb1288-report-justified-numeric-control
*> rules: [GR-13.15.4-2, 2014-GR-13.15.3-2, 2002-GR-13.13.3-2]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
      *> The control of pb1288-report-justified-numeric: the clause stands beside a
      *> picture of a category that its syntax rule permits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1288REPORTJUSTIFIEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1288REPORTJUSTIFIEC.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE.
           03  LINE 1.
               05  COLUMN 1 PIC XX JUSTIFIED SOURCE WN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
