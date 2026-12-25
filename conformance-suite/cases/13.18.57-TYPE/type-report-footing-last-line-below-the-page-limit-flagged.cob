      *>--- conformance-case
      *> id: type-report-footing-last-line-below-the-page-limit-flagged
      *> rules: [GR-13.18.57.4-8, 2014-GR-13.18.57.3-8,
      *>    2002-GR-13.16.55.3-8, SR-13.18.35.3-6, 2014-SR-13.18.35.2-6,
      *>    2002-SR-13.16.33.2-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a syntax rule
      *>    of the LINE clause forbids relative lines that exceed the
      *>    lower limit, and the integers of the source give both"}
      *> control: type-footings-with-their-last-line-on-the-page-limit
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR8g: "The lower limit for a page footing or
      *> report footing is the page limit." §2023:13.18.35.3 SR6d:
      *> where a group has absolute lines and "ends in a set of
      *> relative lines", "they shall not cause the report group's
      *> lower limit to be exceeded".
      *> The report footing has line 19 and then LINE PLUS 2, line 21;
      *> the page limit is 20. No integer exceeds the page limit, so
      *> the lower limit of the group alone refuses it. Fails if the
      *> lower limit is not checked for a report footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52RFLIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M52RFLIM.TXT".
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
<<         03  LINE PLUS 2.
               05  COLUMN 1 PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
