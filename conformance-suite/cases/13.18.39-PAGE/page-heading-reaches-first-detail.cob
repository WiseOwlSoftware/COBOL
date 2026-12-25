      *>--- conformance-case
      *> id: page-heading-reaches-first-detail
      *> rules: [2002-GR-13.16.37.3-2, 2014-GR-13.18.39.3-2,
      *>    GR-13.18.39.4-2, 2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the LINE clause of
      *>    the heading and the PAGE clause show it"}
      *> control: page-heading-reaches-first-detail-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.4 GR2d (§2014:13.18.39.3 GR2d, §2002:13.16.37.3
      *> GR2d): "Any report heading (when not on a page by itself) or
      *> page heading shall be defined so that it terminates before this
      *> line", the line of the FIRST DETAIL phrase.
      *> FIRST DETAIL is 5, and the page heading is on line 5. In the
      *> control it is on line 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHREACH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "phreach.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2
           FIRST DETAIL 5 LAST DETAIL 10 FOOTING 12.
<<     01  PH1 TYPE PH LINE 5.
           03  COLUMN 1 PIC X VALUE "P".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
