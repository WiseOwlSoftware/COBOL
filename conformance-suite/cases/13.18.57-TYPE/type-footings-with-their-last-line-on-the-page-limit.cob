      *>--- conformance-case
      *> id: type-footings-with-their-last-line-on-the-page-limit
      *> rules: [GR-13.18.57.4-8, 2014-GR-13.18.57.3-8,
      *>    2002-GR-13.16.55.3-8, SR-13.18.35.3-6, 2014-SR-13.18.35.2-6,
      *>    2002-SR-13.16.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> type-page-footing-last-line-below-the-page-limit-flagged and
      *> of type-report-footing-last-line-below-the-page-limit-flagged:
      *> the last line of each footing is line 20, the page limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52FLIMC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M52FLIMC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R1 R2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  TYPE PF.
           03  LINE 19.
               05  COLUMN 1 PIC X VALUE "P".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "Q".
       RD  R2 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  D2 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  TYPE RF.
           03  LINE 19.
               05  COLUMN 1 PIC X VALUE "F".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
