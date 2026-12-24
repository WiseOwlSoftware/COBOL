      *>--- conformance-case
      *> id: 2002-SR-13_7_4-p2-legal
      *> rules: [2002-SR-13.7.4-p2, 2014-SR-13.8.4-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.7.4 p2 (Report section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5).
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-NAME.
       01  RH-LINE TYPE REPORT HEADING LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "TITLE".
       01  RF-LINE TYPE REPORT FOOTING LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RH-SEC SECTION.
           USE BEFORE REPORTING RH-LINE.
       RH-PARA.
           DISPLAY "HEADING".
       DET-SEC SECTION.
           USE BEFORE REPORTING DET-LINE.
       DET-PARA.
           DISPLAY "DETAIL " WS-NAME.
       RF-SEC SECTION.
           USE BEFORE REPORTING RF-LINE.
       RF-PARA.
           DISPLAY "FOOTING".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "ALPHA" TO WS-NAME
           GENERATE DET-LINE
           MOVE "GAMMA" TO WS-NAME
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
