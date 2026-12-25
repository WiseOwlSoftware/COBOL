      *>--- conformance-case
      *> id: c13r-line-unpaged-absolute-flagged
      *> rules: [2002-SR-13.16.33.2-5, 2014-SR-13.18.35.2-5,
      *>     SR-13.18.35.3-5, 1985-SR-XIII.3.15.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-line-clause-unpaged-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR5 "If the report is not divided into pages,
      *> all its LINE clauses shall be relative."
      *> The LINE clause is absolute in a report without a PAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLN32.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rlnu.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
<<         03  LINE 5.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
