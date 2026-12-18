      *>--- conformance-case
      *> id: 2002-GR-13_16_37_3-4
      *> rules: [2002-GR-13.16.37.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.37.3 GR4 (PAGE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RHPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RHPAGE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING IS 2
           FIRST DETAIL IS 10
           LAST DETAIL IS 15
           FOOTING IS 18.
       01  RH-GRP TYPE IS REPORT HEADING
           NEXT GROUP IS NEXT PAGE.
           05  LINE NUMBER IS 16.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "TITLE".
       01  DET TYPE IS DETAIL
           LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RH-USE SECTION.
           USE BEFORE REPORTING RH-GRP.
       RH-PARA.
           DISPLAY "RH AT LINE 16".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE REPORT-FILE.
           DISPLAY "DONE".
           STOP RUN.
