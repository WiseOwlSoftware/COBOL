      *>--- conformance-case
      *> id: GR-13_18_54_4-9
      *> rules: [GR-13.18.54.4-9, 2014-GR-13.18.54.3-9,
      *>    FMT-13.18.54.2]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR9 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.54.4 GR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMMULT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-A PIC 9(3).
       01  W-B PIC 9(3).
       01  W-OUT PIC 9(3).
       01  W-OUT-E PIC ZZ9.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE W-A.
           05 COLUMN 5 PIC 9(3) SOURCE W-B.
       01  FOOT TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT-AB COLUMN 1 PIC 9(3) SUM W-A W-B.
           05 TOT-A COLUMN 5 PIC 9(3) SUM W-A.
           05 TOT-B COLUMN 9 PIC 9(3) SUM W-B.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FOOT-USE SECTION.
           USE BEFORE REPORTING FOOT.
       FOOT-PARA.
           MOVE TOT-AB TO W-OUT
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E
           MOVE TOT-A TO W-OUT
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E
           MOVE TOT-B TO W-OUT
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 3 TO W-A
           MOVE 10 TO W-B
           GENERATE DET
           MOVE 5 TO W-A
           MOVE 20 TO W-B
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
