      *>--- conformance-case
      *> id: sum-counter-second-addend-with-upon-85-control
      *> rules: [1985-SR-XIII.3.19.3-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> sum-counter-second-addend-with-upon-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUM2UPC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SUM2UPC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       01  WS-B PIC 99 VALUE 8.
       01  WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL WS-K PAGE LIMIT 20.
       01  DET-A TYPE DE LINE PLUS 1.
           02  D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01  TYPE CF WS-K LINE PLUS 1.
           02  K-SUM COLUMN 1 PIC 999 SUM WS-A.
       01  TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC 999 SUM WS-A WS-B UPON DET-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
