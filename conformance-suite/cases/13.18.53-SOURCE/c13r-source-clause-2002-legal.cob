      *>--- conformance-case
      *> id: c13r-source-clause-2002-legal
      *> rules: [2002-SR-13.16.51.2-3, 2014-SR-13.18.53.2-3,
      *>     SR-13.18.53.3-3, 2002-SR-13.16.51.2-4,
      *>     2014-SR-13.18.53.2-4, SR-13.18.53.3-4,
      *>     2002-SR-13.16.51.2-6, 2014-SR-13.18.53.2-6,
      *>     SR-13.18.53.3-6, 2002-SR-13.16.51.2-7,
      *>     2014-SR-13.18.53.2-7, SR-13.18.53.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the SOURCE clause syntax rules whose
      *> violations are the flagged tests c13r-source-*: each of those is
      *> this program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSOL2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rsrc.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 6.
       01  AL PIC A(3) VALUE "ABC".
       01  XS PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9(3) SOURCE IS XS.
           03  COLUMN 5 PIC 9(3) SOURCE IS N + 1.
           03  COLUMN 9 PIC 9(3) SOURCE IS N ROUNDED.
           03  PI COLUMN 13 PIC 9 VALUE 1.
           03  COLUMN 15 PIC 9(3) SOURCE IS N.
           03  COLUMN 19 PIC 9(3) SOURCE IS M + 1.
           03  COLUMN 23 PIC 9(3) SOURCE IS LINE-COUNTER OF R1.
           03  COLUMNS ARE 27 31 PIC 9(3) SOURCES ARE N M.
           03  COLUMNS ARE 35 39 PIC 9(3) SOURCES ARE (N + 1) (M).
           03  COLUMN 43 PIC 9(3) SOURCE IS N.
       01  TYPE CF FINAL LINE PLUS 1.
           03  SC COLUMN 1 PIC 9(4) SUM N.
           03  COLUMN 6 PIC 9(4) SOURCE IS SC.
       RD  R2 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  D2 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9(3) SOURCE IS M.
       01  TYPE CF FINAL LINE PLUS 1.
           03  SC2 COLUMN 1 PIC 9(4) SUM M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
