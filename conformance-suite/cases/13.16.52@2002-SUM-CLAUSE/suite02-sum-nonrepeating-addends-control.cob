      *>--- conformance-case
      *> id: suite02-sum-nonrepeating-addends-control
      *> rules: [2002-SR-13.16.52.2-3]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of suite02-sum-nonrepeating-addends-flagged: the
      *> program with SA and SB moved to the control footing of the
      *> lower level of control WS-K, a different report group. It
      *> displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3SUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "TW3SUB.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 2.
       01  WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-K PAGE LIMIT IS 10 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-A.
       01  CFK TYPE CONTROL FOOTING WS-K LINE PLUS 1.
           05  SA COLUMN 1 PIC 99 SUM WS-A.
           05  SB COLUMN 5 PIC 99 SUM WS-A.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT COLUMN 9 PIC 999 SUM SA SB.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
