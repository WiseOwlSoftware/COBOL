      *>--- conformance-case
      *> id: SR-13_18_35_3-5
      *> rules: [SR-13.18.35.3-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.35.3 SR5 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTREL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS REL-REPORT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-N  PIC 9 VALUE 0.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  REL-REPORT.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 2.
           05  COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE REL-REPORT
           MOVE LINE-COUNTER OF REL-REPORT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           PERFORM 3 TIMES
               ADD 1 TO WS-N
               GENERATE DET-LINE
               MOVE LINE-COUNTER OF REL-REPORT TO WS-LC
               MOVE WS-LC TO WS-LC-E
               DISPLAY WS-LC-E
           END-PERFORM
           TERMINATE REL-REPORT
           CLOSE RPT-FILE
           STOP RUN.
