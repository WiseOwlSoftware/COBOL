      *>--- conformance-case
      *> id: c13n2-sum-upon-qualified-by-file-name-ok
      *> rules: [SR-13.18.54.3-7, 2014-SR-13.18.54.2-7]
      *> accept: [85, 2014, 2023]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13n2-sum-upon-qualified-by-file-name: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2204F349B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13n2s.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 99 VALUE 7.
       01 WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT 20.
       01 DET-A TYPE DE LINE PLUS 1.
          02 D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01 TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 1 PIC 999 SUM WS-A UPON DET-A OF R-1.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
