      *>--- conformance-case
      *> id: c13r-line-clause-unpaged-legal
      *> rules: [2002-SR-13.16.33.2-3, 2014-SR-13.18.35.2-3,
      *>     SR-13.18.35.3-3, 2002-SR-13.16.33.2-5,
      *>     2014-SR-13.18.35.2-5, SR-13.18.35.3-5,
      *>     1985-SR-XIII.3.15.3-1, 1985-SR-XIII.3.15.3-5]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form, in a report not divided into pages, of
      *> the LINE clause syntax rules whose violations are the flagged
      *> tests c13r-line-unpaged-*: each of those is this report with the
      *> marked line changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLNUL.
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
           03  LINE PLUS 999.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
