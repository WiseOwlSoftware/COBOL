      *>--- conformance-case
      *> id: suite85-report-heading-above-the-heading-line
      *> rules: [1985-GR-XIII.3.10.6-1, 1985-SR-XIII.3.8.3-8,
      *>    1985-GR-XIII.3.8.4-1]
      *> flag: {kind: syntax, at: [85], why: "the line number of
      *>    the report heading and the HEADING phrase show it"}
      *> control: pb1270_report_page_region_boundaries
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.6 GR1, upper limit rule of the report
      *> heading: its first line number is the line number of the
      *> HEADING phrase. HEADING is 2 and the report heading is on
      *> line 1.
      *> A compiler without the upper limit accepts the marked
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85RHU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S85RHUR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 4
           LAST DETAIL 9 FOOTING 9.
<<     01  H1 TYPE REPORT HEADING LINE 1.
           03  COLUMN 1 PIC X VALUE "H".
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
