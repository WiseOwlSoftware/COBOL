      *>--- conformance-case
      *> id: 2002-FMT-13_16_52_1
      *> rules: [2002-FMT-13.16.52.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.52.1 (SUM clause). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-AMT PIC 9(3).
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL
           PAGE LIMIT IS 60 LINES.
       01  DETL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE W-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 2.
           05 TOT1 COLUMN 1 PIC 9(5)
              SUM OF W-AMT UPON DETL.
           05 TOT2 COLUMN 10 PIC 9(5)
              SUM OF W-AMT * 2 UPON DETL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 10 TO W-AMT
           GENERATE DETL
           MOVE 20 TO W-AMT
           GENERATE DETL
           MOVE 30 TO W-AMT
           GENERATE DETL
           DISPLAY TOT1
           DISPLAY TOT2
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
