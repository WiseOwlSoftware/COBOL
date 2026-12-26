      *>--- conformance-case
      *> id: usage_report_item_display
      *> rules: [SR-13.18.60.3-7, 2014-SR-13.18.60.2-7,
      *>    2002-SR-13.16.58.2-6, 1985-SR-XIII.3.21.3-3, FMT-13.15.2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR7: "Only the DISPLAY or NATIONAL phrase may
      *> be specified in any USAGE clause associated with a report
      *> group item."
      *> The control of usage-report-item-binary: the same program with
      *> the violation removed (the report group item specifies
      *> DISPLAY).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C008.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c5u001.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 9(4) VALUE 1234.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9(4) SOURCE W USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
