      *>--- conformance-case
      *> id: type-footing-at-its-limit-below-an-or-page-heading
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7, SR-13.18.35.3-6, 2014-SR-13.18.35.2-6,
      *>    2002-SR-13.16.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> type-footing-above-its-limit-below-an-or-page-heading-flagged:
      *> the footing of MO is on line 3, the line following the control
      *> heading of YR, which has the OR PAGE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYCFLIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYCFLIC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  YR PIC 9 VALUE 1.
       01  MO PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE YR MO PAGE LIMIT IS 10 LINES
           HEADING 1 FIRST DETAIL 2.
       01  TYPE CONTROL HEADING YR OR PAGE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "H".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       01  TYPE CONTROL FOOTING MO LINE 3.
           03 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
