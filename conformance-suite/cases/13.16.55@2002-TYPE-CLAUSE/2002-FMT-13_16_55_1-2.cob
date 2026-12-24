      *>--- conformance-case
      *> id: 2002-FMT-13_16_55_1-2
      *> rules: [2002-FMT-13.16.55.1, 2014-FMT-13.18.57.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.55.1 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPESP.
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
       01  WS-K      PIC X.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE WS-K.
       01  TYPE IS CH FOR WS-K.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(3) VALUE "HD-".
               10  COLUMN 4 PIC X SOURCE WS-K.
       01  DET TYPE IS DE.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 999 SOURCE WS-VAL.
       01  TYPE IS CONTROL FOOTING ON WS-K.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(3) VALUE "FT-".
               10  COLUMN 4 PIC ZZ9 SUM WS-VAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-K
           MOVE 5 TO WS-VAL
           GENERATE DET
           MOVE "B" TO WS-K
           MOVE 7 TO WS-VAL
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
