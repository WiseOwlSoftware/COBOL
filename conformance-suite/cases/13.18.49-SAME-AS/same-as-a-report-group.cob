      *>--- conformance-case
      *> id: same-as-a-report-group
      *> rules: [SR-13.18.49.3-7, 2014-SR-13.18.49.2-7,
      *>    2002-SR-13.16.47.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same_as_a_working_storage_group_beside_reports
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR7: "Data-name-1 shall reference an
      *> elementary item or a level 1 group item described in the file,
      *> working-storage, local-storage, or linkage section."
      *> Data-name-1 is a level 1 group of the report section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5S001.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "c5s001.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W1.
           05  W2 PIC X.
<<     01  S SAME AS DL.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
