      *>--- conformance-case
      *> id: SR-13_18_35_3-7
      *> rules: [SR-13.18.35.3-7]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.35.3 SR7 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXTPG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  W-LC PIC 99.
       01  W-P1 PIC 99.
       01  W-P2 PIC 99.
       01  W-D  PIC 9.
       01  W-LC-E PIC Z9.
       01  W-D-E PIC X.
       REPORT SECTION.
       RD  RPT1
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 19.
       01  DTL TYPE IS DETAIL.
           05  LINE NUMBER IS 5 ON NEXT PAGE.
               10  COLUMN 1 PIC X(5) VALUE "FIRST".
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN 1 PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT1.
           GENERATE DTL.
           MOVE LINE-COUNTER TO W-LC.
           MOVE PAGE-COUNTER TO W-P1.
           MOVE W-LC TO W-LC-E
           DISPLAY W-LC-E.
           GENERATE DTL.
           MOVE LINE-COUNTER TO W-LC.
           MOVE PAGE-COUNTER TO W-P2.
           MOVE W-LC TO W-LC-E
           DISPLAY W-LC-E.
           COMPUTE W-D = W-P2 - W-P1.
           MOVE W-D TO W-D-E
           DISPLAY W-D-E.
           TERMINATE RPT1.
           CLOSE RPT-FILE.
           STOP RUN.
