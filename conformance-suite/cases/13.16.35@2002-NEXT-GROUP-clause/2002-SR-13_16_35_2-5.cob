      *>--- conformance-case
      *> id: 2002-SR-13_16_35_2-5
      *> rules: [2002-SR-13.16.35.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.35.2 SR5 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Expected 1,2 match GR4c and the page advance, but DISPLAY
      *> WS-PAGE shows an unedited numeric item (PIC 9), which breaks
      *> the suite's portability rules; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGPF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PAGE PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 15
           FOOTING 18.
       01  DL TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS NEXT PAGE.
           05  COLUMN 1 PIC X(5) VALUE "DTAIL".
       01  TYPE IS PAGE FOOTING
           LINE NUMBER IS 19.
           05  COLUMN 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           GENERATE DL
           MOVE PAGE-COUNTER OF RPT TO WS-PAGE
           DISPLAY WS-PAGE
           GENERATE DL
           MOVE PAGE-COUNTER OF RPT TO WS-PAGE
           DISPLAY WS-PAGE
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
