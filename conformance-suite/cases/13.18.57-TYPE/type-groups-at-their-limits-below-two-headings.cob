      *>--- conformance-case
      *> id: type-groups-at-their-limits-below-two-headings
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7, SR-13.18.35.3-6, 2014-SR-13.18.35.2-6,
      *>    2002-SR-13.16.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> type-footing-on-the-lower-of-two-or-page-headings-flagged and
      *> type-control-heading-on-the-next-higher-one-flagged: the
      *> footing of MO in R1 and the heading of DY in R2 are on line 4,
      *> which follows the headings of YR and MO on the lines 2 and 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12TLC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M12TLC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  YR PIC 9 VALUE 1.
       01  MO PIC 9 VALUE 1.
       01  DY PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE YR MO PAGE LIMIT IS 10 LINES
           HEADING 1 FIRST DETAIL 2.
       01  TYPE CONTROL HEADING YR OR PAGE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "Y".
       01  TYPE CONTROL HEADING MO OR PAGE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "M".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       01  TYPE CONTROL FOOTING MO LINE 4.
           03 COLUMN 1 PIC X VALUE "F".
       RD  R2 CONTROLS ARE YR MO DY PAGE LIMIT IS 10 LINES
           HEADING 1 FIRST DETAIL 2.
       01  TYPE CONTROL HEADING YR OR PAGE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "Y".
       01  TYPE CONTROL HEADING MO LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "M".
       01  TYPE CONTROL HEADING DY LINE 4.
           03 COLUMN 1 PIC X VALUE "D".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
