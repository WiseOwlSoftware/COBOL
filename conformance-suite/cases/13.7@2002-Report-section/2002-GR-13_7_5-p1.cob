      *>--- conformance-case
      *> id: 2002-GR-13_7_5-p1
      *> rules: [2002-GR-13.7.5-p1, 2014-GR-13.8.3-p1,
      *>    2014-GR-13.8.5-p1, 2014-GR-13.14-p1, 2002-GR-13.12-p1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.7.5 p1 (Report section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> expected lines are right, but the test DISPLAYs WS-P and WS-L,
      *> unedited numeric items whose DISPLAY form the 2002 text leaves
      *> to the implementor; it breaks the portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N            PIC 99 VALUE 0.
       01  WS-P            PIC Z9.
       01  WS-L            PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 8.
       01  TYPE PAGE HEADING LINE 1.
           05  COLUMN 1    PIC X(5) VALUE "TITLE".
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1    PIC 99 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           PERFORM 6 TIMES
               ADD 1 TO WS-N
               GENERATE DL
           END-PERFORM
           MOVE PAGE-COUNTER TO WS-P
           MOVE LINE-COUNTER TO WS-L
           DISPLAY "P=" WS-P " L=" WS-L
           PERFORM 2 TIMES
               ADD 1 TO WS-N
               GENERATE DL
           END-PERFORM
           MOVE PAGE-COUNTER TO WS-P
           MOVE LINE-COUNTER TO WS-L
           DISPLAY "P=" WS-P " L=" WS-L
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
