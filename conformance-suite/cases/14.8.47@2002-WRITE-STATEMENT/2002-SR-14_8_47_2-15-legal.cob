      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-15-legal
      *> rules: [2002-SR-14.8.47.2-15, 2014-SR-14.9.47.2-15,
      *>    2002-FMT-14.8.47.1]
      *> accept: [2002, 2014]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR15 (WRITE statement). An output test: the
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
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           DISPLAY "OPEN " WS-STAT
           MOVE "LINE ONE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 0 LINES
           DISPLAY "WRITE0 " WS-STAT
           MOVE "LINE TWO" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 2 LINES
           DISPLAY "WRITE2 " WS-STAT
           MOVE "LINE THREE" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
           DISPLAY "WRITE1 " WS-STAT
           WRITE PRT-REC BEFORE 1
           DISPLAY "BEFORE " WS-STAT
           WRITE PRT-REC AFTER ADVANCING 1
           DISPLAY "AFTER " WS-STAT
           CLOSE PRT-FILE
           DISPLAY "CLOSE " WS-STAT
           STOP RUN.
