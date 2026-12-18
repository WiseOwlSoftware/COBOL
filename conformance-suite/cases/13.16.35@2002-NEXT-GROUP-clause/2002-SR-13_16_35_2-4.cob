      *>--- conformance-case
      *> id: 2002-SR-13_16_35_2-4
      *> rules: [2002-SR-13.16.35.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.35.2 SR4 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15
           FOOTING 18.
       01  D1 TYPE IS DETAIL LINE NUMBER IS 5
           NEXT GROUP IS PLUS 3.
           05  COLUMN 1 PIC X(5) VALUE "FIRST".
       01  D2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPTFILE
           INITIATE RPT
           GENERATE D1
           MOVE LINE-COUNTER OF RPT TO WS-LC
           DISPLAY "LC=" WS-LC
           GENERATE D2
           MOVE LINE-COUNTER OF RPT TO WS-LC
           DISPLAY "LC=" WS-LC
           TERMINATE RPT
           CLOSE RPTFILE
           STOP RUN.
