      *>--- conformance-case
      *> id: 2002-GR-13_16_52_3-7
      *> rules: [2002-GR-13.16.52.3-7]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.3 GR7 (SUM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMTWICE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-X       PIC 9(3).
       01  W-OUT     PIC 9(3).
       01  W-OUT-E PIC ZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE W-X.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT COLUMN 1 PIC 9(3) SUM W-X W-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE.
           INITIATE RPT.
           MOVE 5 TO W-X.
           GENERATE DL.
           MOVE 7 TO W-X.
           GENERATE DL.
           MOVE TOT TO W-OUT.
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E.
           TERMINATE RPT.
           CLOSE REPORT-FILE.
           STOP RUN.
