      *>--- conformance-case
      *> id: 2002-SR-13_7_5_1_3-p3
      *> rules: [2002-SR-13.7.5.1.3-p3, 2014-SR-13.8.5.1.3-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.5.1.3 p3 (Physical subdivisions of a report). A
      *> refusal: the rule forbids line 19 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL5092 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w2 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTFNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NUM  PIC 999 VALUE 123.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL PAGE LIMIT IS 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 R-NUM  COLUMN 1 PIC 999 SOURCE WS-NUM.
       01  TOTAL-LINE TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05 R-TOTAL COLUMN 1 PIC 9(5) SUM R-NUM.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION LENGTH (TOTAL-LINE)
           STOP RUN.
