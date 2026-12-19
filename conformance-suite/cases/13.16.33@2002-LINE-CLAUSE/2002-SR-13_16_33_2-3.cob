      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-3
      *> rules: [2002-SR-13.16.33.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.2 SR3 (LINE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Integer-1 specifies an absolute line number. Integer-2
      *> specifies a relative line number. Neither ... shall exceed the
      *> page limit; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
       01  WS-PC PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE NUMBER IS 3.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "ALPHA".
           05  LINE NUMBER IS PLUS 2.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "BETA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           DISPLAY "LC=" WS-LC " PC=" WS-PC
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           DISPLAY "LC=" WS-LC " PC=" WS-PC
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
