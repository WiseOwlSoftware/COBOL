      *>--- conformance-case
      *> id: c13r-page-no-integer-flagged
      *> rules: [2002-SR-13.16.37.2-2, 2014-SR-13.18.39.2-2,
      *>     SR-13.18.39.3-2, 1985-FMT-XIII.3.8.2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-page-clause-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.3 SR2 "Either integer-1 or integer-2 or both
      *> shall be specified."
      *> The PAGE clause states neither integer-1 nor integer-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPG01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rpage.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS R1.
       REPORT SECTION.
<<     RD  R1 PAGE LIMIT.
       01  D1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
