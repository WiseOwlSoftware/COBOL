      *>--- conformance-case
      *> id: c13r-page-columns-legal
      *> rules: [2002-SR-13.16.37.2-3, 2014-SR-13.18.39.2-3,
      *>     SR-13.18.39.3-3, 2002-SR-13.16.37.2-6,
      *>     2014-SR-13.18.39.2-6, SR-13.18.39.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the PAGE clause rules about the column
      *> width and LAST CONTROL HEADING, whose violations are the flagged
      *> tests c13r-page-*: each of those is this program with the PAGE
      *> clause changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPGCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rpage.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE 60 LINES 132 COLUMNS HEADING 1 FIRST DE 5 LAST CH 8
           LAST DE 8 FOOTING 9.
       01  D1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
