      *>--- conformance-case
      *> id: 2002-SR-13_7_3-p2
      *> rules: [2002-SR-13.7.3-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.3 p2 (Report section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTACT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC 9 SOURCE IS WS-N.
       01  RF-G TYPE IS REPORT FOOTING LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DL.
       D1-P.
           DISPLAY "DETAIL " WS-N.
       D2 SECTION.
           USE BEFORE REPORTING RF-G.
       D2-P.
           DISPLAY "FOOTING".
       END DECLARATIVES.
       MAIN-S SECTION.
       M-P.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           MOVE 1 TO WS-N
           GENERATE DL
           TERMINATE R1
           INITIATE R1
           MOVE 2 TO WS-N
           GENERATE DL
           TERMINATE R1
           CLOSE RPT-FILE
           STOP RUN.
