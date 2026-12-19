      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-7
      *> rules: [2002-SR-13.16.33.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.2 SR7 (LINE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: SR7:
      *> NEXT PAGE only in the first LINE clause; GR5a and GR7 give
      *> lines 3 then 4 each time. But WS-LC is unedited numeric PIC 99
      *> and is DISPLAYed; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNNP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "LNNP.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES.
       01  DL TYPE IS DETAIL.
           05 LINE NUMBER IS 3 ON NEXT PAGE.
              10 COLUMN 1 PIC X(5) VALUE "FIRST".
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DL
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC1=" WS-LC
           GENERATE DL
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC2=" WS-LC
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
