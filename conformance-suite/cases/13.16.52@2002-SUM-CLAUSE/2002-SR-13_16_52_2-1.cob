      *>--- conformance-case
      *> id: 2002-SR-13_16_52_2-1
      *> rules: [2002-SR-13.16.52.2-1, 2014-SR-13.18.54.2-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.2 SR1 (SUM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMADD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMADD.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  A-IN PIC 9(4) VALUE 0.
       01  B-IN PIC 9(4) VALUE 0.
       01  W-OUT PIC 9(4) VALUE 0.
       01  W-OUT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(4) SOURCE A-IN.
           05 COLUMN 6 PIC 9(4) SOURCE B-IN.
       01  FOOT TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT COLUMN 1 PIC 9(4) SUM A-IN SUM B-IN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SHOW-TOT SECTION.
           USE BEFORE REPORTING FOOT.
       SHOW-TOT-P.
           MOVE TOT TO W-OUT
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO A-IN
           MOVE 2 TO B-IN
           GENERATE DET
           MOVE 10 TO A-IN
           MOVE 20 TO B-IN
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
