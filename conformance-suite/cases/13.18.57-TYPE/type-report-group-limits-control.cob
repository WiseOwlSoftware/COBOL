      *>--- conformance-case
      *> id: type-report-group-limits-control
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7, GR-13.18.57.4-8,
      *>    2014-GR-13.18.57.3-8, 2002-GR-13.16.55.3-8,
      *>    SR-13.18.35.3-6, 2014-SR-13.18.35.2-6,
      *>    2002-SR-13.16.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of four refusals, each this program with one line
      *> number changed:
      *> type-lower-control-heading-on-the-higher-one-flagged,
      *> type-page-heading-above-the-heading-integer-flagged,
      *> type-report-footing-above-the-heading-integer-flagged and
      *> type-control-heading-below-the-last-control-heading-flagged.
      *> Every group is on the last line its limit allows.
      *> §2023:13.18.57.4 GR7 a), d) 2 and f), GR8 d).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10LIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M10LIM.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R1 R2 R3.
       WORKING-STORAGE SECTION.
       01  YR PIC 9 VALUE 1.
       01  MO PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE YR MO PAGE LIMIT IS 10 LINES
           HEADING 1 FIRST DETAIL 2.
       01  TYPE CONTROL HEADING YR OR PAGE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "Y".
       01  TYPE CONTROL HEADING MO LINE 3.
           03 COLUMN 1 PIC X VALUE "M".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       RD  R2 PAGE LIMIT IS 10 LINES
           HEADING 2 FIRST DETAIL 4.
       01  TYPE PAGE HEADING LINE 2.
           03 COLUMN 1 PIC X VALUE "P".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       01  TYPE REPORT FOOTING LINE 2 NEXT PAGE.
           03 COLUMN 1 PIC X VALUE "F".
       RD  R3 CONTROL IS MO PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3 LAST CONTROL HEADING 10
           LAST DETAIL 15 FOOTING 18.
       01  TYPE CONTROL HEADING MO LINE 10.
           03 COLUMN 1 PIC X VALUE "M".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
