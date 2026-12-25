      *>--- conformance-case
      *> id: c13n2-sum-upon-detail-of-another-report-ok
      *> rules: [1985-SR-XIII.3.19.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13n2-sum-upon-detail-of-another-report: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2563B4509.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13n2s.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORTS ARE R-1 R-2.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 99 VALUE 7.
       01 WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT 20.
       01 DET-A TYPE DE LINE PLUS 1.
          02 D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01 TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 1 PIC 999 SUM WS-A UPON DET-A.
       RD R-2 PAGE LIMIT 20.
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
