      *>--- conformance-case
      *> id: SR-14_9_16_3-3
      *> rules: [SR-14.9.16.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.16.3 SR3 (GENERATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RWOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE IS GLOBAL
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-TXT PIC X(5) VALUE "HELLO" IS GLOBAL.
       01  WS-CNT PIC 9 VALUE 0 IS GLOBAL.
       01  WS-LC  PIC 99.
       01  WS-CNT-E PIC X.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT IS GLOBAL
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 1.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) SOURCE WS-TXT.
       PROCEDURE DIVISION.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           CALL "INNER"
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "GENERATED " WS-CNT-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LINE " WS-LC-E
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           GENERATE DET-LINE
           ADD 1 TO WS-CNT
           GENERATE DET-LINE
           ADD 1 TO WS-CNT
           GENERATE DET-LINE
           ADD 1 TO WS-CNT
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
