      *>--- conformance-case
      *> id: 2002-FMT-13_16_35_1
      *> rules: [2002-FMT-13.16.35.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.35.1 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-TXT    PIC X(5) VALUE SPACES.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 1
           LAST DETAIL 20.
       01  DET TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS + 2.
           05  COLUMN 1 PIC X(5) SOURCE WS-TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "FIRST" TO WS-TXT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "NEXT GROUP + OK"
           STOP RUN.
