      *>--- conformance-case
      *> id: GR-13_18_54_4-10
      *> rules: [GR-13.18.54.4-10, 2014-GR-13.18.54.3-10]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR10 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.54.4 GR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMABS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9 VALUE 1.
       01  WS-AMT  PIC 999 VALUE 0.
       01  WS-SHOW PIC X VALUE "N".
       01  WS-OUT  PIC 9(4) VALUE 0.
       01  WS-OUT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-KEY.
           05  D-AMT COLUMN 3 PIC 999 SOURCE WS-AMT.
       01  TYPE CONTROL FOOTING WS-KEY LINE PLUS 1.
           05  CF-TOT COLUMN 7 PIC 9(4) SUM D-AMT
               PRESENT WHEN WS-SHOW = "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO WS-KEY
           MOVE 10 TO WS-AMT
           GENERATE DL
           MOVE 20 TO WS-AMT
           GENERATE DL
           MOVE "N" TO WS-SHOW
           MOVE 2 TO WS-KEY
           MOVE 5 TO WS-AMT
           GENERATE DL
           MOVE CF-TOT TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           MOVE "Y" TO WS-SHOW
           MOVE 3 TO WS-KEY
           MOVE 1 TO WS-AMT
           GENERATE DL
           MOVE CF-TOT TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
