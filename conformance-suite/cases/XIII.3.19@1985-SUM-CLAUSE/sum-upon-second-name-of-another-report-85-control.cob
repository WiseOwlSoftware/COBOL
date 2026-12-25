      *>--- conformance-case
      *> id: sum-upon-second-name-of-another-report-85-control
      *> rules: [1985-SR-XIII.3.19.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> sum-upon-second-name-of-another-report-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPON2RPC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "UPON2RPC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R-1 R-2.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL PAGE LIMIT 20.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  DET-B TYPE DE LINE PLUS 1.
           02  COLUMN 4 PIC 99 SOURCE WS-A.
       01  TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC 999 SUM WS-A UPON DET-A DET-B.
       RD  R-2 PAGE LIMIT 20.
       01  DET-C TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
