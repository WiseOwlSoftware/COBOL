      *>--- conformance-case
      *> id: c13r-type-report-body-group-legal
      *> rules: [2002-SR-13.16.55.2-15, 2014-SR-13.18.57.2-15,
      *>     SR-13.18.57.3-15, 1985-SR-XIII.3.20.3-7]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the rule whose violation is the
      *> flagged test c13r-type-report-no-body-group-flagged: that test
      *> is this report with its one group a REPORT HEADING. The marked
      *> line is that group, the only one of a report that lacks a body
      *> group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRBDL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rrbd.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
