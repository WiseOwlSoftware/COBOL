      *>--- conformance-case
      *> id: type-report-heading-alone-on-the-page-limit
      *> rules: [GR-13.18.57.4-8, 2014-GR-13.18.57.3-8,
      *>    2002-GR-13.16.55.3-8, SR-13.18.35.3-6, 2014-SR-13.18.35.2-6,
      *>    2002-SR-13.16.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> type-report-heading-alone-below-the-page-limit-flagged: the
      *> last line of the report heading is line 20, the page limit. It
      *> is past FIRST DETAIL, line 4, which limits only a report
      *> heading that shares its page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M702RHAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M702RHAC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  TYPE RH NEXT GROUP NEXT PAGE.
           03  LINE 19.
               05  COLUMN 1 PIC X VALUE "H".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "I".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
