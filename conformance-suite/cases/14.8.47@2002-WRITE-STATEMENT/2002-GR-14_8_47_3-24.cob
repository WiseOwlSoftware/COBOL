      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-24
      *> rules: [2002-GR-14.8.47.3-24, 2014-SR-14.9.47.2-19,
      *>    2014-GR-14.9.47.3-25]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-21, 2014-A.3-31, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR24 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRNEOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PRTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT
           LINAGE IS 10 LINES WITH FOOTING AT 8.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT
           WRITE PRT-REC FROM "LINE ONE" AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   MOVE "EOP" TO WS-FLAG
                   DISPLAY "EOP BRANCH"
               NOT AT END-OF-PAGE
                   MOVE "NEOP" TO WS-FLAG
                   DISPLAY "NOT EOP BRANCH"
           END-WRITE
           DISPLAY "AFTER WRITE " WS-FLAG
           CLOSE PRT
           STOP RUN.
