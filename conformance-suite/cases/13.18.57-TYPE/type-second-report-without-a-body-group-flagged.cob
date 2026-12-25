      *>--- conformance-case
      *> id: type-second-report-without-a-body-group-flagged
      *> rules: [2002-SR-13.16.55.2-15, 2014-SR-13.18.57.2-15,
      *>    SR-13.18.57.3-15]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the report
      *>     description entry R2, which has no body group, and the report
      *>     group description entry that is its one group, whose TYPE is
      *>     REPORT HEADING"}
      *> control: type-two-reports-with-body-groups
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR15 (§2014:13.18.57.2 SR15,
      *> §2002:13.16.55.2 SR15): "Each report description shall include
      *> at least one body group." R1 has a DETAIL; R2 has a REPORT
      *> HEADING alone. Fails if only the first report description is
      *> looked at, or one body group is enough for the report section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TY2RPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TY2RPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1.
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
<<     RD  R2.
<<     01  TYPE RH LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
