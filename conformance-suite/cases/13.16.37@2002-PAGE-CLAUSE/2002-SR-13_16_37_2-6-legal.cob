      *>--- conformance-case
      *> id: 2002-SR-13_16_37_2-6-legal
      *> rules: [2002-SR-13.16.37.2-6, 2014-SR-13.18.39.2-6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.37.2 SR6 (PAGE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: SR6:
      *> integer-6 (8) and integer-7 (8) may be equal. Details on lines
      *> 3-8 put 20 details on 4 pages, but WS-PG PIC 9 is an unedited
      *> numeric item that is DISPLAYed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9(3) VALUE 0.
       01  WS-PG   PIC Z.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES
           HEADING IS 2
           FIRST DETAIL IS 3
           LAST DETAIL IS 8
           FOOTING IS 8.
       01  TYPE IS PAGE HEADING LINE NUMBER IS 2.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "HEAD".
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9(3) SOURCE IS WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           ADD 1 TO WS-N
           GENERATE DL
           MOVE PAGE-COUNTER TO WS-PG
           DISPLAY "PAGE AFTER 1: " WS-PG
           PERFORM 19 TIMES
               ADD 1 TO WS-N
               GENERATE DL
           END-PERFORM
           MOVE PAGE-COUNTER TO WS-PG
           DISPLAY "PAGE AFTER 20: " WS-PG
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
