      *>--- conformance-case
      *> id: report-footing-own-page-past-the-page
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
      *> HEADING is 2 and the page limit is 20. The report footing,
      *> which has a page of its own by the NEXT PAGE phrase, is on
      *> line 21. Fails if a footing that shares no page is checked
      *> against the HEADING line only. The report groups of the
      *> control stand on the lines 2, 9 and 20 of such a page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109H03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M109H03.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 2 FIRST DETAIL 6
           LAST DETAIL 12 FOOTING 15.
       01  D1 TYPE DETAIL LINE 6.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  TYPE REPORT FOOTING.
<<         03  LINE 21 ON NEXT PAGE.
               05  COLUMN 1 PIC X(3) VALUE "RF1".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
