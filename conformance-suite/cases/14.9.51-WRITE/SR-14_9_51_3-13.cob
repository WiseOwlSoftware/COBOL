      *>--- conformance-case
      *> id: SR-14_9_51_3-13
      *> rules: [SR-14.9.51.3-13, 2014-SR-14.9.47.2-13, DOC-A.3-37]
      *> accept: {from: 2014}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR13 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINWRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 20 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99.
       01  WS-B PIC 99.
       01  WS-D PIC 99.
       01  WS-D-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE "LINE ONE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO WS-A
           MOVE "LINE TWO" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 3 LINES
           MOVE LINAGE-COUNTER TO WS-B
           COMPUTE WS-D = WS-B - WS-A
           MOVE WS-D TO WS-D-E
           DISPLAY "DIFF " WS-D-E
           MOVE WS-B TO WS-A
           MOVE "LINE THREE" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO WS-B
           COMPUTE WS-D = WS-B - WS-A
           MOVE WS-D TO WS-D-E
           DISPLAY "DIFF " WS-D-E
           CLOSE PRT-FILE
           STOP RUN.
