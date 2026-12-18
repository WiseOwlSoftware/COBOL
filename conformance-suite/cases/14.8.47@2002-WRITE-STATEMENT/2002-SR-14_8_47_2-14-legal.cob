      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-14-legal
      *> rules: [2002-SR-14.8.47.2-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR14 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTADV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "WRTADV.OUT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE.
       01  PRT-REC            PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT            PIC XX.
       01  WS-LINES           PIC 9(2) VALUE 2.
       01  WS-SKIP            PIC S9(4) BINARY VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           DISPLAY "OPEN " WS-STAT
           MOVE "LINE ONE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING WS-LINES LINES
           DISPLAY "WRITE1 " WS-STAT
           ADD 1 TO WS-LINES
           MOVE "LINE TWO" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING WS-LINES LINES
           DISPLAY "WRITE2 " WS-STAT
           MOVE "LINE THREE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING WS-SKIP LINE
           DISPLAY "WRITE3 " WS-STAT
           CLOSE PRT-FILE
           DISPLAY "CLOSE " WS-STAT
           DISPLAY "LINES " WS-LINES
           STOP RUN.
