      *>--- conformance-case
      *> id: c13r-report-item-group-in-function-flagged
      *> rules: [2002-SR-13.7.5.1.3-p3, 2014-SR-13.8.5.1.3-p3,
      *>     SR-13.8.6.2.3-p3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-report-item-function-elementary-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.8.6.2.3 "A report item referenced in a function
      *> identifier or inline method invocation shall be an elementary
      *> report item."
      *> T1, a report group, is referenced in a function identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRI01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rritm.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 7.
       01  W PIC ZZZ9.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 60 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           05 R-NUM COLUMN 1 PIC 9(3) SOURCE N.
       01  T1 TYPE CF FINAL LINE PLUS 1.
           05 R-TOTAL COLUMN 1 PIC 9(5) SUM N.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION LENGTH (T1) TO W
           DISPLAY W
           STOP RUN.
