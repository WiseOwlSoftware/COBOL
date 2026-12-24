      *>--- conformance-case
      *> id: GR-13_18_54_4-11
      *> rules: [GR-13.18.54.4-11]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR11 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMABS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMABS.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT  PIC 999.
       01  WS-FLAG PIC X.
       01  WS-OUT  PIC 9999.
       01  WS-OUT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(3) VALUE "AMT".
               10  D-AMT COLUMN 5 PIC 999 SOURCE WS-AMT
                   PRESENT WHEN WS-FLAG = "Y".
       01  FIN-FOOT TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 2.
               10  TOT COLUMN 1 PIC 9999 SUM D-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FOOT-SEC SECTION.
           USE BEFORE REPORTING FIN-FOOT.
       FOOT-PARA.
           MOVE TOT TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY "TOTAL " WS-OUT-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 10 TO WS-AMT
           MOVE "Y" TO WS-FLAG
           GENERATE DET
           MOVE 20 TO WS-AMT
           MOVE "N" TO WS-FLAG
           GENERATE DET
           MOVE 30 TO WS-AMT
           MOVE "Y" TO WS-FLAG
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
