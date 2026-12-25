      *>--- conformance-case
      *> id: c13r-report-item-function-elementary-legal
      *> rules: [2002-SR-13.7.5.1.3-p3, 2014-SR-13.8.5.1.3-p3,
      *>     SR-13.8.6.2.3-p3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the report item rule whose violation
      *> is the flagged test c13r-report-item-group-in-function-flagged:
      *> that test is this program with the report group as the argument
      *> of the function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRIFL.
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
           MOVE FUNCTION LENGTH (R-TOTAL) TO W
           DISPLAY W
           STOP RUN.
