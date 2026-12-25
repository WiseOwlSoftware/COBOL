      *>--- conformance-case
      *> id: c13n2-sum-counter-of-higher-footing-85-ok
      *> rules: [1985-SR-XIII.3.19.3-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13n2-sum-counter-of-higher-footing-85: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C27D656AB8.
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
       RD R-1 CONTROLS ARE FINAL WS-K PAGE LIMIT 20.
       01 DET-A TYPE DE LINE PLUS 1.
          02 D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01 TYPE CF WS-K LINE PLUS 1.
          02 COLUMN 1 PIC 999 SUM WS-A.
       01 TYPE CF FINAL LINE PLUS 1.
          02 F-SUM COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
