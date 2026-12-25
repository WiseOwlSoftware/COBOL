      *>--- conformance-case
      *> id: c13r-page-limit-over-9999-flagged
      *> rules: [2002-SR-13.16.37.2-5, 2014-SR-13.18.39.2-5,
      *>     SR-13.18.39.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-page-clause-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.3 SR5 "Integer-1 shall not exceed 9999."
      *> Integer-1 is 10000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPG02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rpage.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS R1.
       REPORT SECTION.
<<     RD  R1 PAGE 10000.
       01  D1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
