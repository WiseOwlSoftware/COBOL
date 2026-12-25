      *>--- conformance-case
      *> id: report-heading-own-page-above-the-heading
      *> rules: [GR-13.18.39.4-4, 2014-GR-13.18.39.3-4,
      *>    2002-GR-13.16.37.3-4]
      *> flag: {kind: syntax, at: {from: 2002}, why:
      *>    "the LINE clause and the PAGE clause show it"}
      *> control: suite23_report_heading_and_footing_region
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.4 GR4 (§2014:13.18.39.3 GR4,
      *> §2002:13.16.37.3 GR4): "A report heading or report footing
      *> on a page by itself may occupy any region of the page from
      *> HEADING integer-3 through the page limit integer-1".
      *> HEADING is 2 and the page limit is 20. The report heading,
      *> which has a page of its own by NEXT GROUP NEXT PAGE, is on
      *> line 1. Fails if a heading that shares no page is checked
      *> against the page limit only. The report groups of the
      *> control stand on the lines 2, 9 and 20 of such a page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109H01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M109H01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 2 FIRST DETAIL 6
           LAST DETAIL 12 FOOTING 15.
       01  TYPE REPORT HEADING NEXT GROUP NEXT PAGE.
<<         03  LINE 1.
               05  COLUMN 1 PIC X(3) VALUE "RH1".
       01  D1 TYPE DETAIL LINE 6.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
