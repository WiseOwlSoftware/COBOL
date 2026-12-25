      *>--- conformance-case
      *> id: c13r-page-limit-over-999-flagged
      *> rules: [1985-SR-XIII.3.8.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13r-page-clause-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.3 SR2 "Integer-1 must not exceed three
      *> significant digits in length."
      *> Integer-1 is 1000, which has four significant digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPG20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rpage.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS R1.
       REPORT SECTION.
<<     RD  R1 PAGE 1000.
       01  D1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
