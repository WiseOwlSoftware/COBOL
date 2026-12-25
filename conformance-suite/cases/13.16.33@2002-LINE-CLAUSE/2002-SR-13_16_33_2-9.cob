      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-9
      *> rules: [2002-SR-13.16.33.2-9, 2014-SR-13.18.35.2-9,
      *>    2014-FMT-8.4.2.15.1, 2002-FMT-8.4.2.14.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.2 SR9 (LINE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR9CH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X VALUE "A".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 18.
       01  CH-GRP TYPE IS CONTROL HEADING WS-KEY OR PAGE.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "HEAD:".
              10 COLUMN 7 PIC X SOURCE WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "-----".
       01  DL TYPE IS DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X SOURCE WS-KEY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           GENERATE DL
           IF PAGE-COUNTER OF RPT = 1
               DISPLAY "PAGE 1"
           ELSE
               DISPLAY "PAGE OTHER"
           END-IF
           IF LINE-COUNTER OF RPT > 0
               DISPLAY "LINES WRITTEN"
           ELSE
               DISPLAY "NO LINES"
           END-IF
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "REPORT DONE"
           STOP RUN.
