      *>--- conformance-case
      *> id: type-footing-above-its-limit-below-an-or-page-heading-flagged
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7, SR-13.18.35.3-6, 2014-SR-13.18.35.2-6,
      *>    2002-SR-13.16.33.2-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a syntax rule
      *>     of the LINE clause forbids a line above the upper limit, and
      *>     the integers of the report description give the limit"}
      *> control: type-footing-at-its-limit-below-an-or-page-heading
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR7 d) 4 (§2014:13.18.57.3 GR7,
      *> §2002:13.16.55.3 GR7): the upper limit of a control footing is
      *> "the line following the last line of the lowest-level control
      *> heading with an OR PAGE phrase at the same level as the control
      *> footing, or higher." That heading is the one of YR, a level
      *> above the footing of MO; it is printed on line 2, FIRST DETAIL,
      *> so the limit is line 3. No line shall appear above the upper limit
      *> (§2023:13.18.35.3 SR6 c), and the footing has line 2, which is
      *> the FIRST DETAIL integer. Fails if only an OR PAGE heading of
      *> the footing's own level moves the limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYCFLIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYCFLIM.TXT".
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
<<     01  TYPE CONTROL FOOTING MO LINE 2.
           03 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
