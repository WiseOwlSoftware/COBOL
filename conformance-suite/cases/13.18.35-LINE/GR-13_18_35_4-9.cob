      *>--- conformance-case
      *> id: GR-13_18_35_4-9
      *> rules: [GR-13.18.35.4-9, 2014-GR-13.18.35.3-1,
      *>    2014-GR-13.18.35.3-9, FMT-13.18.35.2, 2014-FMT-13.18.35.1,
      *>    2002-GR-13.16.33.3-1, GR-13.18.35.4-1,
      *>    2002-GR-13.16.33.3-9, 2002-FMT-13.16.33.1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR9 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.35.4 GR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RWLINE.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-L PIC 99.
       01  WS-P PIC 99.
       01  WS-L-E PIC Z9.
       01  WS-P-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 1
           LAST DETAIL 20.
       01  DET TYPE IS DETAIL.
           03  LINE NUMBER IS 2 5 PLUS 3.
               05  COLUMN NUMBER IS 1 PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-L
           MOVE PAGE-COUNTER OF RPT TO WS-P
           MOVE WS-L TO WS-L-E
           MOVE WS-P TO WS-P-E
           DISPLAY "L=" WS-L-E " P=" WS-P-E
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-L
           MOVE PAGE-COUNTER OF RPT TO WS-P
           MOVE WS-L TO WS-L-E
           MOVE WS-P TO WS-P-E
           DISPLAY "L=" WS-L-E " P=" WS-P-E
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
