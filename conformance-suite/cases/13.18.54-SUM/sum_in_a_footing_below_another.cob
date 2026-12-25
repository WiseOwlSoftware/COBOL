      *>--- conformance-case
      *> id: sum_in_a_footing_below_another
      *> rules: [2002-SR-13.16.52.2-3, 2014-SR-13.18.54.2-4,
      *>    SR-13.18.54.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> Control of sum-of-an-item-of-a-higher-footing-flagged: the
      *> footing of WS-K sums an item of the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMHIGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "sumhigh.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       01  WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL WS-K PAGE LIMIT 20.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  TYPE CF WS-K LINE PLUS 1.
           02  COLUMN 1 PIC 999 SUM WS-A.
       01  TYPE CF FINAL LINE PLUS 1.
           02  F-SUM COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
