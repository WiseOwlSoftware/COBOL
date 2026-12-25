      *>--- conformance-case
      *> id: c13r-page-clause-legal
      *> rules: [2002-SR-13.16.37.2-2, 2014-SR-13.18.39.2-2,
      *>     SR-13.18.39.3-2, 2002-SR-13.16.37.2-5,
      *>     2014-SR-13.18.39.2-5, SR-13.18.39.3-5,
      *>     2002-SR-13.16.37.2-6, 2014-SR-13.18.39.2-6,
      *>     SR-13.18.39.3-6, 1985-SR-XIII.3.8.3-2, 1985-FMT-XIII.3.8.2,
      *>     1985-SR-XIII.3.8.3-3, 1985-SR-XIII.3.8.3-4,
      *>     1985-SR-XIII.3.8.3-5, 1985-SR-XIII.3.8.3-6,
      *>     1985-SR-XIII.3.8.3-7]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the PAGE clause syntax rules whose
      *> violations are the flagged tests c13r-page-*: each of those is
      *> this program with the PAGE clause changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPAGL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rpage.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE 60 HEADING 1 FIRST DETAIL 5
           LAST DETAIL 8 FOOTING 9.
       01  D1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
