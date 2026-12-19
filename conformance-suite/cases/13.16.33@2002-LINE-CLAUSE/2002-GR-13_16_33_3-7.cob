      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-7
      *> rules: [2002-GR-13.16.33.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.3 GR7 (LINE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: GR7 b)
      *> relative: new line number = integer-2 + LINE-COUNTER: 3, 3+2=5,
      *> 5+3=8; but the test DISPLAYs WS-LC, an unedited numeric item,
      *> which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 30 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 25.
       01  DET TYPE IS DETAIL.
           03  LINE NUMBER IS 3.
               05  COLUMN 1 PIC X(5) VALUE "LINE1".
           03  LINE NUMBER IS PLUS 2.
               05  COLUMN 1 PIC X(5) VALUE "LINE2".
           03  LINE NUMBER IS PLUS 3.
               05  COLUMN 1 PIC X(5) VALUE "LINE3".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY WS-LC
           GENERATE DET
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY WS-LC
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
