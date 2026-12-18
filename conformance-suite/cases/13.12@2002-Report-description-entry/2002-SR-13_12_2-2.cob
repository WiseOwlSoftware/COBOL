      *>--- conformance-case
      *> id: 2002-SR-13_12_2-2
      *> rules: [2002-SR-13.12.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.12.2 SR2 (Report description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-TXT     PIC X(5) VALUE "HELLO".
       01  WS-PC      PIC 9.
       01  WS-LC      PIC 9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
               HEADING IS 1
               FIRST DETAIL IS 3
               LAST DETAIL IS 15
           CONTROL IS FINAL.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE LINE-COUNTER OF RPT TO WS-LC
           DISPLAY "PAGE " WS-PC
           DISPLAY "LINE " WS-LC
           GENERATE DL
           TERMINATE RPT
           CLOSE REPORT-FILE
           DISPLAY "DONE"
           STOP RUN.
