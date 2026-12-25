      *>--- conformance-case
      *> id: type-report-heading-alone-below-the-page-limit-flagged
      *> rules: [GR-13.18.57.4-8, 2014-GR-13.18.57.3-8,
      *>    2002-GR-13.16.55.3-8, SR-13.18.35.3-6, 2014-SR-13.18.35.2-6,
      *>    2002-SR-13.16.33.2-6, GR-13.18.39.4-4,
      *>    2014-GR-13.18.39.3-4, 2002-GR-13.16.37.3-4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a syntax rule
      *>    of the LINE clause forbids relative lines that exceed the
      *>    lower limit, and the integers of the source give both"}
      *> control: type-report-heading-alone-on-the-page-limit
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR8a: "The lower limit for a report heading
      *> that appears on a page by itself is the page limit."
      *> §2023:13.18.35.3 SR6d: where a group has absolute lines and
      *> "ends in a set of relative lines", "they shall not cause the
      *> report group's lower limit to be exceeded".
      *> NEXT GROUP NEXT PAGE leaves the report heading alone on its
      *> page. It has line 19 and then LINE PLUS 2, line 21; the page
      *> limit is 20. No integer exceeds the page limit, so the lower
      *> limit of the group alone refuses it. Fails if a report heading
      *> with a page of its own has no lower limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M702RHA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M702RHA.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  TYPE RH NEXT GROUP NEXT PAGE.
           03  LINE 19.
               05  COLUMN 1 PIC X VALUE "H".
<<         03  LINE PLUS 2.
               05  COLUMN 1 PIC X VALUE "I".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
