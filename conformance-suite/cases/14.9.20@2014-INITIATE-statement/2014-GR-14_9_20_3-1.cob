      *>--- conformance-case
      *> id: 2014-GR-14_9_20_3-1
      *> rules: [2014-GR-14.9.20.3-1]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.20.3 GR1 (INITIATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1SZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "gr1sz.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WS-B    PIC 9     VALUE 3.
       01  E-OUT   PIC ZZ9.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-B.
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  S1 COLUMN 1 PIC 999 SUM WS-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           MOVE 90 TO S1.
           INITIATE R.
           MOVE S1 TO E-OUT.
           DISPLAY "S=" E-OUT.
           GENERATE DL.
           MOVE S1 TO E-OUT.
           DISPLAY "S=" E-OUT.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
