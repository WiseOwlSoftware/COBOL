      *>--- conformance-case
      *> id: GR-13_18_57_4-8
      *> rules: [GR-13.18.57.4-8, 2014-GR-13.18.57.3-8,
      *>    2014-FMT-13.14.1, 2002-GR-13.16.55.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR8 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWLIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PH-COUNT     PIC 9 VALUE 0.
       01  WS-AMT          PIC 99 VALUE 5.
       01  WS-PH-COUNT-E PIC X.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE FINAL
           PAGE LIMIT IS 10 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 5
           FOOTING 7.
       01  PH-LINE TYPE IS PAGE HEADING LINE NUMBER IS 2.
           05  COLUMN 1 PIC X(6) VALUE "HEADER".
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 99 SOURCE WS-AMT.
       01  CF-LINE TYPE IS CONTROL FOOTING FINAL
               LINE NUMBER IS PLUS 2.
           05  COLUMN 1 PIC X(5) VALUE "TOTAL".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PH-LINE.
       PH-PARA.
           ADD 1 TO WS-PH-COUNT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           PERFORM 3 TIMES
               GENERATE DET-LINE
           END-PERFORM
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE WS-PH-COUNT TO WS-PH-COUNT-E
           DISPLAY "PAGE HEADINGS: " WS-PH-COUNT-E
           STOP RUN.
