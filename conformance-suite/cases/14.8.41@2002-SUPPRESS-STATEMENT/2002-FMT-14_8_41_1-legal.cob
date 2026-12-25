      *>--- conformance-case
      *> id: 2002-FMT-14_8_41_1-legal
      *> rules: [2002-FMT-14.8.41.1, 2014-FMT-14.9.41.1, FMT-14.9.45.2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.41.1 (SUPPRESS statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPPR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REP-FILE ASSIGN TO "SUPPROUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REP-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N            PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES
           HEADING 1
           FIRST DETAIL 1.
       01  D1 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1-SEC SECTION.
           USE BEFORE REPORTING D1.
       D1-PARA.
           IF WS-N = 2
               SUPPRESS
           END-IF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT REP-FILE
           INITIATE RPT
           MOVE 2 TO WS-N
           GENERATE D1
           TERMINATE RPT
           CLOSE REP-FILE
           DISPLAY "SUPPRESS WITHOUT PRINTING ACCEPTED"
           STOP RUN.
