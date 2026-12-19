      *>--- conformance-case
      *> id: FMT-13_18_16_2
      *> rules: [FMT-13.18.16.2]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.16.2 (CONTROL clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY         PIC X.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE FINAL WS-KEY.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1   PIC X SOURCE WS-KEY.
       01  CF-KEY TYPE CONTROL FOOTING WS-KEY LINE PLUS 1.
           05  COLUMN 1   PIC X(3) VALUE "END".
       01  CF-FIN TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  COLUMN 1   PIC X(5) VALUE "FINAL".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-KEY-USE SECTION.
           USE BEFORE REPORTING CF-KEY.
       CF-KEY-PARA.
           DISPLAY "CF KEY".
       CF-FIN-USE SECTION.
           USE BEFORE REPORTING CF-FIN.
       CF-FIN-PARA.
           DISPLAY "CF FINAL".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           GENERATE DL
           MOVE "A" TO WS-KEY
           GENERATE DL
           MOVE "B" TO WS-KEY
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
