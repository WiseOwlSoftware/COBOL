      *>--- conformance-case
      *> id: 2002-GR-13_16_32_3-6
      *> rules: [2002-GR-13.16.32.3-6, 2014-GR-13.18.34.3-6,
      *>    GR-13.18.34.4-6]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.32.3 GR6 (LINAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINAGE6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "LINOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT
           LINAGE IS PG LINES.
       01  PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  PG PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO PG
           OPEN OUTPUT PRT
           MOVE 2 TO PG
           MOVE "LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           IF LINAGE-COUNTER > 2
               DISPLAY "OPEN VALUE KEPT"
           ELSE
               DISPLAY "OPEN VALUE LOST"
           END-IF
           WRITE PRT-REC AFTER ADVANCING PAGE
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           IF LINAGE-COUNTER < 3
               DISPLAY "NEW SIZE APPLIED"
           ELSE
               DISPLAY "NEW SIZE IGNORED"
           END-IF
           CLOSE PRT
           STOP RUN.
