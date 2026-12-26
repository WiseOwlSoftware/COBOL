      *>--- conformance-case
      *> id: type-lower-control-heading-on-the-higher-one-flagged
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7, SR-13.18.35.3-6,
      *>    2014-SR-13.18.35.2-6, 2002-SR-13.16.33.2-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a syntax rule
      *>     of the LINE clause forbids a line above the upper limit or
      *>     below the lower limit, and the integers of the report
      *>     description give the limits"}
      *> control: type-report-group-limits-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR7 d) 2 (§2014:13.18.57.3 GR7,
      *> §2002:13.16.55.3 GR7): for a control heading at a lower level
      *> than the highest one with an OR PAGE phrase, "the upper limit
      *> is the line following the last line of the next higher-level
      *> control heading." The heading of YR has the phrase and is on
      *> line 2, FIRST DETAIL, so the limit of the heading of MO is
      *> line 3, and it has line 2. No line shall appear above the
      *> upper limit (§2023:13.18.35.3 SR6). Fails if FIRST DETAIL is
      *> the upper limit of every control heading.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10LIM1.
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
<<     01  TYPE CONTROL HEADING MO LINE 2.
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
