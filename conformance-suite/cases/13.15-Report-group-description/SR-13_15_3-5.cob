      *>--- conformance-case
      *> id: SR-13_15_3-5
      *> rules: [SR-13.15.3-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.15.3 SR5 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPECLS.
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
       01  WS-LINE PIC 99.
       01  WS-PAGE-E PIC X.
       01  WS-LINE-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 18.
       01  TYPE PAGE HEADING.
           05  LINE 1.
               10  COLUMN 1 PIC X(5) VALUE "HEAD ".
       01  DET-LINE TYPE DETAIL.
           05  LINE 5.
               10  COLUMN 1 PIC X(5) VALUE "DETL ".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           MOVE PAGE-COUNTER OF RPT TO WS-PAGE
           MOVE LINE-COUNTER OF RPT TO WS-LINE
           MOVE WS-PAGE TO WS-PAGE-E
           DISPLAY "PAGE " WS-PAGE-E
           MOVE WS-LINE TO WS-LINE-E
           DISPLAY "LINE " WS-LINE-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
