      *>--- conformance-case
      *> id: SR-13_18_35_3-9
      *> rules: [SR-13.18.35.3-9]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.35.3 SR9 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCHPG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RWCHPG.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X VALUE "A".
       01  WS-CNT PIC 9 VALUE 0.
       01  WS-I   PIC 99 VALUE 0.
       01  WS-CNT-E PIC X.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY
           PAGE LIMIT IS 10 LINES
           HEADING 1 FIRST DETAIL 2 LAST DETAIL 10.
       01  CH-KEY TYPE IS CONTROL HEADING WS-KEY OR PAGE.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X SOURCE WS-KEY.
       01  DL TYPE IS DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC 99 SOURCE WS-I.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CH-USE SECTION.
           USE BEFORE REPORTING CH-KEY.
       CH-USE-P.
           ADD 1 TO WS-CNT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RFILE
           INITIATE RPT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
              GENERATE DL
           END-PERFORM
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "CH COUNT " WS-CNT-E
           MOVE "B" TO WS-KEY
           GENERATE DL
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "CH COUNT " WS-CNT-E
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
