      *>--- conformance-case
      *> id: SR-14_9_51_3-18
      *> rules: [SR-14.9.51.3-18, 2014-FMT-14.9.47.1,
      *>    2014-SR-14.9.47.2-17]
      *> accept: {from: 2014}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR18 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "WRPAGE.TXT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES WITH FOOTING AT 9.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE "FIRST LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING PAGE
           DISPLAY "PAGE WRITE " WS-STAT
           MOVE "SECOND LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   DISPLAY "EOP"
               NOT AT END-OF-PAGE
                   DISPLAY "NOT EOP"
           END-WRITE
           DISPLAY "LINE WRITE " WS-STAT
           CLOSE PRT-FILE
           STOP RUN.
