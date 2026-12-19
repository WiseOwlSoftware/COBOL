      *>--- conformance-case
      *> id: SR-8_4_3_15_3-3
      *> rules: [SR-8.4.3.15.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.15.3 SR3 (Report counters). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTRSEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X                PIC 99.
       01  WS-Y                PIC 99.
       01  WS-X-E PIC Z9.
       01  WS-Y-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS 5.
           05  COLUMN 1        PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE LINE-COUNTER OF RPT TO WS-X
           MOVE WS-X TO WS-X-E
           DISPLAY WS-X-E
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-X
           MOVE WS-X TO WS-X-E
           DISPLAY WS-X-E
           COMPUTE WS-Y = LINE-COUNTER OF RPT + 1
           MOVE WS-Y TO WS-Y-E
           DISPLAY WS-Y-E
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
