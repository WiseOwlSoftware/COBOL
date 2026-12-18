      *>--- conformance-case
      *> id: 2002-SR-13_16_52_2-2
      *> rules: [2002-SR-13.16.52.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.52.2 SR2 (SUM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMCAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-VAL    PIC 999.
       01  WS-OUT    PIC 999.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE FINAL.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 999 SOURCE WS-VAL.
       01  TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  TOT-CTR COLUMN 1 PIC ZZ9 SUM WS-VAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 5 TO WS-VAL
           GENERATE DET
           MOVE 7 TO WS-VAL
           GENERATE DET
           MOVE TOT-CTR TO WS-OUT
           DISPLAY "TOTAL " WS-OUT
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
