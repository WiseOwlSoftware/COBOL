      *>--- conformance-case
      *> id: pb5244_report_footing_above_page_footing_next_group-control
      *> rules: [1985-GR-XIII.3.10.10-1, 1985-GR-XIII.3.10.9-5]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5244_report_footing_above_page_footing_next_group: the
      *> report footing is on line 20, one greater than the final
      *> LINE-COUNTER setting of the page footing, 19.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5244BC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5244CR.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES HEADING 3 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 16.
       01  TYPE PAGE FOOTING LINE 17 NEXT GROUP PLUS 2.
           05  COLUMN 1 PIC X(4) VALUE "PF17".
       01  RFG TYPE REPORT FOOTING LINE 20.
           05  COLUMN 1 PIC X(2) VALUE "RF".
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "DL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
