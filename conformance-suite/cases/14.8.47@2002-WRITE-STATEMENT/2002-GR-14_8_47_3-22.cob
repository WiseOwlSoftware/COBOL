      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-22
      *> rules: [2002-GR-14.8.47.3-22, 2014-GR-14.9.47.3-23]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-21, 2014-A.3-31, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR22 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRINT-FILE ASSIGN TO "EOPOUT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRINT-FILE
           LINAGE IS 5 LINES WITH FOOTING AT 4.
       01  PR-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRINT-FILE
           PERFORM 3 TIMES
               ADD 1 TO WS-N
               MOVE "LINE" TO PR-REC
               WRITE PR-REC BEFORE ADVANCING 1 LINE
                   AT END-OF-PAGE
                       MOVE WS-N TO WS-N-E
                       DISPLAY "EOP AT " WS-N-E
                   NOT AT END-OF-PAGE
                       MOVE WS-N TO WS-N-E
                       DISPLAY "OK " WS-N-E
               END-WRITE
           END-PERFORM
           CLOSE PRINT-FILE
           STOP RUN.
