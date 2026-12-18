      *>--- conformance-case
      *> id: 2002-FMT-13_13_1
      *> rules: [2002-FMT-13.13.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.1 (Report group description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGDESC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS ITEM-RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(4) VALUE ZERO.
       REPORT SECTION.
       RD  ITEM-RPT
           PAGE LIMIT IS 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 9(4) USAGE IS DISPLAY
               BLANK WHEN ZERO SOURCE WS-AMT
               PRESENT WHEN WS-AMT > 0.
           05  COLUMN 10 PIC X(4) VALUE "ITEM" GROUP INDICATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE ITEM-RPT
           MOVE 10 TO WS-AMT
           GENERATE DETAIL-LINE
           MOVE 20 TO WS-AMT
           GENERATE DETAIL-LINE
           TERMINATE ITEM-RPT
           CLOSE RPT-FILE
           DISPLAY "GENERATED"
           STOP RUN.
