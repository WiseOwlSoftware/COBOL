      *>--- conformance-case
      *> id: usage-report-item-binary
      *> rules: [SR-13.18.60.3-7, 2014-SR-13.18.60.2-7,
      *>    2002-SR-13.16.58.2-6, 1985-SR-XIII.3.21.3-3,
      *>    GR-13.15.4-2, 2014-GR-13.15.3-2,
      *>    2002-GR-13.13.3-2]
      *> flag: {kind: syntax, at: {from: 85}, why: "a syntax rule of
      *>    the clause, which the general rule applies to the entry"}
      *> control: usage_report_item_display
      *> requires: [A.3-15, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR7: "Only the DISPLAY or NATIONAL phrase may
      *> be specified in any USAGE clause associated with a report
      *> group item."
      *> §2023:13.15.4 GR2 says of the clauses of a report group
      *> description entry that they "shall obey the syntax rules and
      *> general rules defined for each clause".
      *> The elementary report group item specifies USAGE BINARY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U001.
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
<<         03  COLUMN 1 PIC 9(4) SOURCE W USAGE BINARY.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
