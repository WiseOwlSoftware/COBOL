      *>--- conformance-case
      *> id: SR-13_18_35_3-8
      *> rules: [SR-13.18.35.3-8]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.35.3 SR8 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEXTPG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-L1 PIC 99.
       01  WS-L2 PIC 99.
       01  WS-P1 PIC 99.
       01  WS-D  PIC 99.
       01  WS-L1-E PIC Z9.
       01  WS-L2-E PIC Z9.
       01  WS-D-E PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS 3 ON NEXT PAGE.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       01  TYPE IS REPORT FOOTING LINE NUMBER IS 2 ON NEXT PAGE.
           05 COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
           OPEN OUTPUT REPFILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER TO WS-L1
           MOVE PAGE-COUNTER TO WS-P1
           GENERATE DET
           MOVE LINE-COUNTER TO WS-L2
           COMPUTE WS-D = PAGE-COUNTER - WS-P1
           TERMINATE RPT
           CLOSE REPFILE
           MOVE WS-L1 TO WS-L1-E
           DISPLAY WS-L1-E
           MOVE WS-L2 TO WS-L2-E
           DISPLAY WS-L2-E
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           STOP RUN.
