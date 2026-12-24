      *>--- conformance-case
      *> id: GR-8_4_3_15_4-3
      *> rules: [GR-8.4.3.15.4-3, 2014-GR-8.4.2.15.3-3]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.15.4 GR3 (Report counters). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "LCTEST.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 50.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE LINE-COUNTER OF RPT TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           GENERATE DL
           IF LINE-COUNTER OF RPT > 0
               DISPLAY "NONZERO"
           ELSE
               DISPLAY "ZERO"
           END-IF
           TERMINATE RPT
           INITIATE RPT
           MOVE LINE-COUNTER OF RPT TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
