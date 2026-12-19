      *>--- conformance-case
      *> id: SR-13_18_37_3-6
      *> rules: [SR-13.18.37.3-6]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.37.3 SR6 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGABS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-X   PIC X(5) VALUE "ITEM ".
       01  WS-PG  PIC 9.
       01  WS-PG-E PIC X.
       REPORT SECTION.
       RD  RPT1
           PAGE LIMIT IS 30 LINES
           FIRST DETAIL 5
           FOOTING 20.
       01  DET TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS 10.
           05  COLUMN 1 PIC X(5) SOURCE WS-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           GENERATE DET
           MOVE PAGE-COUNTER OF RPT1 TO WS-PG
           MOVE WS-PG TO WS-PG-E
           DISPLAY "PAGE AFTER 1: " WS-PG-E
           GENERATE DET
           GENERATE DET
           MOVE PAGE-COUNTER OF RPT1 TO WS-PG
           MOVE WS-PG TO WS-PG-E
           DISPLAY "PAGE AFTER 3: " WS-PG-E
           TERMINATE RPT1
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
