      *>--- conformance-case
      *> id: usage-report-group-binary
      *> rules: [SR-13.18.60.3-7, 2014-SR-13.18.60.2-7,
      *>    2002-SR-13.16.58.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_report_group_display
      *> requires: [A.3-15, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR7: "Only the DISPLAY or NATIONAL phrase may
      *> be specified in any USAGE clause associated with a report
      *> group item."
      *> The group of the report group description specifies USAGE
      *> BINARY for its elementary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c5u002.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 9(4) VALUE 1234.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
<<         03  USAGE BINARY.
               05  COLUMN 1 PIC 9(4) SOURCE W.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
