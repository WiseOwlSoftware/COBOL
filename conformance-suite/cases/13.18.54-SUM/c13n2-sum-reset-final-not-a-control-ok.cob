      *>--- conformance-case
      *> id: c13n2-sum-reset-final-not-a-control-ok
      *> rules: [SR-13.18.54.3-8, 2014-SR-13.18.54.2-8,
      *>    2002-SR-13.16.52.2-7, 1985-SR-XIII.3.19.3-4]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13n2-sum-reset-final-not-a-control: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2A7EF3CCA.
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
       RD R-1 CONTROL IS WS-K PAGE LIMIT 20.
       01 DET-A TYPE DE LINE PLUS 1.
          02 D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01 TYPE CF WS-K LINE PLUS 1.
          02 COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
