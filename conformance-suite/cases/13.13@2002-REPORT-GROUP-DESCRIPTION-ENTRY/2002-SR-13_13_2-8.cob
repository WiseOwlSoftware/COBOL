      *>--- conformance-case
      *> id: 2002-SR-13_13_2-8
      *> rules: [2002-SR-13.13.2-8]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.13.2 SR8 (Report group description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability rule: never DISPLAY an unedited numeric
      *> item. WS-LC and WS-PC are PIC 99, which 14.9.11.4 GR1 leaves
      *> device form to the implementor; MOVE to numeric-edited; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RWLINE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "WORLD".
       01  WS-LC   PIC Z9.
       01  WS-PC   PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING IS 1
           FIRST DETAIL IS 3
           LAST DETAIL IS 18.
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS 3.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
           05  LINE NUMBER IS 4.
               10  COLUMN NUMBER IS 1 PIC X(5) SOURCE WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DL
           MOVE LINE-COUNTER TO WS-LC
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "LINE " WS-LC
           DISPLAY "PAGE " WS-PC
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
