      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-14-legal
      *> rules: [2002-SR-14.8.47.2-14, 2014-SR-14.9.47.2-14]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-3, 2002-B.3-21, 2014-A.3-9, 2014-A.3-31]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR14 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item.
      *> DISPLAY "LINES " WS-LINES shows PIC 9(2), whose display form
      *> the 2002 text leaves to the implementor (14.9.11.4 GR1); by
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
       01  WS-STAT            PIC XX VALUE SPACES.
       01  WS-LINES           PIC 9(2) VALUE 2.
       01  WS-SKIP            PIC S9(4) BINARY VALUE 1.
       01  WS-LINES-ED        PIC Z9.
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
           MOVE WS-LINES TO WS-LINES-ED
           DISPLAY "LINES " WS-LINES-ED
           STOP RUN.
