      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-4
      *> rules: [2002-SR-13.16.33.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.2 SR4 (LINE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Each
      *> DISPLAY shows WS-LC PIC 99, an unedited numeric item, which the
      *> suite's portability rules forbid. The LINE nesting is valid
      *> under SR4: LINE on 01 D1 alone, LINE on 05 under D2; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 1
           LAST DETAIL 20.
       01  D1 TYPE IS DETAIL LINE NUMBER IS 4.
           05  COLUMN 1 PIC X(5) VALUE "ALPHA".
           05  COLUMN 10 PIC X(4) VALUE "BETA".
       01  D2 TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 3.
               10  COLUMN 1 PIC X(5) VALUE "GAMMA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC0=" WS-LC
           GENERATE D1
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC1=" WS-LC
           GENERATE D2
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC2=" WS-LC
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
