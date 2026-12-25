      *>--- conformance-case
      *> id: c13r-page-last-heading-without-limit-flagged
      *> rules: [2002-SR-13.16.37.2-3, 2014-SR-13.18.39.2-3,
      *>     SR-13.18.39.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-page-columns-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.3 SR3 "The HEADING, FIRST DETAIL, LAST CONTROL
      *> HEADING, LAST DETAIL, or FOOTING phrase may be specified only if
      *> integer-1 is specified."
      *> LAST CONTROL HEADING is specified and integer-1 is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPG14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rpage.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS R1.
       REPORT SECTION.
<<     RD  R1 PAGE 132 COLUMNS LAST CH 8.
       01  D1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
