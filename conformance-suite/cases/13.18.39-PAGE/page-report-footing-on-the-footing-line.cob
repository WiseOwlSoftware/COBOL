      *>--- conformance-case
      *> id: page-report-footing-on-the-footing-line
      *> rules: [GR-13.18.39.4-2, GR-13.18.39.4-4,
      *>    2014-GR-13.18.39.3-2, 2014-GR-13.18.39.3-4,
      *>    2002-GR-13.16.37.3-2, 2002-GR-13.16.37.3-4,
      *>    2002-GR-13.16.55.3-7, 2014-GR-13.18.57.3-7,
      *>    GR-13.18.57.4-7]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the LINE clause
      *>    of the report footing and the FOOTING phrase show it"}
      *> control: page-report-footing-on-the-footing-line-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.4 GR2 g): "Any page footing or report footing
      *> (when not on a page by itself) shall be defined so that it
      *> begins after this line", the FOOTING line. GR4: a report
      *> footing not on a page by itself "is constrained in the same
      *> way as a page heading or page footing respectively."
      *> The report footing shares its page and stands on line 17, the
      *> FOOTING line. The report has no page footing, so no other
      *> group pushes the report footing down. Fails if only a page
      *> footing is compared with the FOOTING integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGRFONFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PGRFONFT.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE RF.
<<         02  LINE 17.
               03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
