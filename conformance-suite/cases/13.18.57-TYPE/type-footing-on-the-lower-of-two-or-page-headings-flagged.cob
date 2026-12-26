      *>--- conformance-case
      *> id: type-footing-on-the-lower-of-two-or-page-headings-flagged
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7, SR-13.18.35.3-6, 2014-SR-13.18.35.2-6,
      *>    2002-SR-13.16.33.2-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a syntax rule
      *>     of the LINE clause forbids a line above the upper limit,
      *>     and the integers of the report description give the limit"}
      *> control: type-groups-at-their-limits-below-two-headings
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR7 d) 4 (§2014:13.18.57.3 GR7,
      *> §2002:13.16.55.3 GR7): the upper limit of a control footing is
      *> "the line following the last line of the lowest-level control
      *> heading with an OR PAGE phrase at the same level as the control
      *> footing, or higher." In R1 the headings of YR and of MO have
      *> the phrase and are on the lines 2 (FIRST DETAIL) and 3, so the
      *> limit of the footing of MO is line 4, and it has line 3
      *> (§2023:13.18.35.3 SR6 c). Fails if the highest-level heading
      *> with the phrase gives the limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12TLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M12TLF.TXT".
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
<<     01  TYPE CONTROL FOOTING MO LINE 3.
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
