      *>--- conformance-case
      *> id: 2002-GR-13_16_55_3-7
      *> rules: [2002-GR-13.16.55.3-7, 2014-GR-13.18.57.3-7,
      *>    2014-FMT-13.18.57.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.55.3 GR7 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Format-1 limits: HEADING 2, FIRST DETAIL 6; GR7 b) and c) put
      *> the page heading at line 3 and the detail at line 6, so the
      *> second GENERATE of absolute line 6 forces a new page; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPLIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "UPLIM.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z9.
       01  WS-PC PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 2
           FIRST DETAIL 6
           LAST DETAIL 15
           FOOTING 18.
       01  TYPE REPORT HEADING.
           03  LINE NUMBER IS 2.
               05  COLUMN 1 PIC X(6) VALUE "REPORT".
       01  TYPE PAGE HEADING.
           03  LINE NUMBER IS 3.
               05  COLUMN 1 PIC X(4) VALUE "PAGE".
       01  DL TYPE DETAIL.
           03  LINE NUMBER IS 6.
               05  COLUMN 1 PIC X(6) VALUE "DETAIL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           INITIATE RPT.
           GENERATE DL.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE PAGE-COUNTER TO WS-PC.
           DISPLAY "LC=" WS-LC " PC=" WS-PC.
           GENERATE DL.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE PAGE-COUNTER TO WS-PC.
           DISPLAY "LC=" WS-LC " PC=" WS-PC.
           TERMINATE RPT.
           CLOSE RFILE.
           STOP RUN.
