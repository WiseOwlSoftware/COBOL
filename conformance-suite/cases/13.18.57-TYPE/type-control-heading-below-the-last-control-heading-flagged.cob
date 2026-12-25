      *>--- conformance-case
      *> id: type-control-heading-below-the-last-control-heading-flagged
      *> rules: [GR-13.18.57.4-8, 2014-GR-13.18.57.3-8,
      *>    2002-GR-13.16.55.3-8, SR-13.18.35.3-6,
      *>    2014-SR-13.18.35.2-6, 2002-SR-13.16.33.2-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a syntax rule
      *>     of the LINE clause forbids a line above the upper limit or
      *>     below the lower limit, and the integers of the report
      *>     description give the limits"}
      *> control: type-report-group-limits-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR8 d) (§2014:13.18.57.3 GR8,
      *> §2002:13.16.55.3 GR8): "The lower limit for a control heading
      *> is the line given by the LAST CONTROL HEADING integer." That
      *> integer is 10 and the heading has line 11, before LAST DETAIL,
      *> 15. No line shall appear below the lower limit
      *> (§2023:13.18.35.3 SR6). Fails if the limit of a control
      *> heading is that of a detail or of the page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10LIM4.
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
<<     01  TYPE CONTROL HEADING MO LINE 11.
           03 COLUMN 1 PIC X VALUE "M".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
