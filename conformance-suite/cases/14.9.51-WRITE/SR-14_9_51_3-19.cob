      *>--- conformance-case
      *> id: SR-14_9_51_3-19
      *> rules: [SR-14.9.51.3-19, 2014-FMT-14.9.47.1,
      *>    2014-SR-14.9.47.2-18, FMT-14.9.51.2]
      *> accept: {from: 2014}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR19 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "EOPOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           PERFORM 2 TIMES
               ADD 1 TO WS-N
               MOVE "LINE" TO PRT-REC
               WRITE PRT-REC BEFORE ADVANCING 1 LINE
                   END-OF-PAGE
                       MOVE WS-N TO WS-N-E
                       DISPLAY "EOP " WS-N-E
                   NOT END-OF-PAGE
                       MOVE WS-N TO WS-N-E
                       DISPLAY "NOT EOP " WS-N-E
               END-WRITE
           END-PERFORM
           CLOSE PRT-FILE
           DISPLAY "DONE"
           STOP RUN.
