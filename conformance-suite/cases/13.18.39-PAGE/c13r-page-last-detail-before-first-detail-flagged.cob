      *>--- conformance-case
      *> id: c13r-page-last-detail-before-first-detail-flagged
      *> rules: [2002-SR-13.16.37.2-6, 2014-SR-13.18.39.2-6,
      *>     SR-13.18.39.3-6, 1985-SR-XIII.3.8.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-page-clause-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.3 SR6 "Integer-3, integer-4, integer-5,
      *> integer-6, integer-7, and integer-1 shall be greater than zero.
      *> Wherever specified, they shall be in ascending order, with
      *> equality allowed."
      *> LAST DETAIL is less than FIRST DETAIL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPG09.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rpage.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS R1.
       REPORT SECTION.
<<     RD  R1 PAGE 60 HEADING 1 FIRST DETAIL 9
           LAST DETAIL 8 FOOTING 9.
       01  D1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
