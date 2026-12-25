      *>--- conformance-case
      *> id: 2014-GR-14_9_45_3-9
      *> rules: [2014-GR-14.9.45.3-9, GR-14.9.49.4-9,
      *>    2002-GR-14.8.45.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.9.45.3 GR9 (USE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR9XF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "gr9xf.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 2.
       01  WS-B PIC 9 VALUE 3.
       01  WS-E PIC ZZ9.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 9 SOURCE WS-A.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  SA COLUMN 1 PIC 99 OCCURS 2 TIMES STEP 4
               SUM WS-A WS-B.
           02  TOT COLUMN 12 PIC 999 SUM SA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR SECTION. USE BEFORE REPORTING CFG.
       BR-P.
           MOVE TOT TO WS-E
           DISPLAY "USE CFG TOT=" WS-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET.
           GENERATE DET.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
