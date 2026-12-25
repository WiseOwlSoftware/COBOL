      *>--- conformance-case
      *> id: sum-of-an-item-of-a-higher-footing-flagged
      *> rules: [2002-SR-13.16.52.2-3, 2014-SR-13.18.54.2-4,
      *>    SR-13.18.54.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sum_in_a_footing_below_another
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR4 (§2014:13.18.54.2 SR4, §2002:13.16.52.2
      *> SR3) lists where data-name-1 may be defined when it is an item
      *> of the report section; for an addend in another control footing
      *> that is a control footing at a lower level of the control
      *> hierarchy. F-SUM is in the footing of FINAL, above the footing
      *> of WS-K that sums it. Fails if a footing at any level is
      *> permitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMHIGH.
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
<<         02  COLUMN 1 PIC 999 SUM F-SUM.
       01  TYPE CF FINAL LINE PLUS 1.
           02  F-SUM COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
