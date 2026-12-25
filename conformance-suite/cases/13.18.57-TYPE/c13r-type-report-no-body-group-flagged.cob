      *>--- conformance-case
      *> id: c13r-type-report-no-body-group-flagged
      *> rules: [2002-SR-13.16.55.2-15, 2014-SR-13.18.57.2-15,
      *>     SR-13.18.57.3-15, 1985-SR-XIII.3.20.3-7]
      *> flag: {kind: syntax, at: {from: 85}, conflict: "the report
      *>     description entry R1, which has no body group, and the report
      *>     group description entry that is its one group, whose TYPE is
      *>     REPORT HEADING"}
      *> control: c13r-type-report-body-group-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR15 "Groups of type DETAIL, CONTROL HEADING,
      *> and CONTROL FOOTING are referred to as body groups. Each report
      *> description shall include at least one body group."
      *> The one group of the report is a REPORT HEADING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRNBG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rrbd.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
<<     RD  R1.
<<     01  TYPE RH LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
