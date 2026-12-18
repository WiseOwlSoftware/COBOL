      *>--- conformance-case
      *> id: 2002-SR-13_12_2-1
      *> rules: [2002-SR-13.12.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.12.2 SR1 (Report description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTONE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PAGE PIC 9.
       01  WS-LINE PIC 9.
       REPORT SECTION.
       RD  RPT.
       01  DETL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE PAGE-COUNTER OF RPT TO WS-PAGE
           MOVE LINE-COUNTER OF RPT TO WS-LINE
           DISPLAY "PAGE " WS-PAGE
           DISPLAY "LINE " WS-LINE
           GENERATE DETL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "REPORT DONE"
           STOP RUN.
