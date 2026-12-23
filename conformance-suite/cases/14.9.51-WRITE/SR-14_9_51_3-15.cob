      *>--- conformance-case
      *> id: SR-14_9_51_3-15
      *> rules: [SR-14.9.51.3-15, 2014-FMT-14.9.47.1,
      *>    2014-SR-14.9.47.2-15]
      *> accept: {from: 2014}
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR15 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTADV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT"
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
           WRITE PRT-REC AFTER ADVANCING 2 LINES
           DISPLAY "WRITE2 " WS-STAT
           MOVE "LINE TWO" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 0 LINES
           DISPLAY "WRITE0 " WS-STAT
           CLOSE PRT-FILE
           DISPLAY "CLOSE " WS-STAT
           STOP RUN.
