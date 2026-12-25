      *>--- conformance-case
      *> id: 2002-SR-8_4_2_14_2-1
      *> rules: [2002-SR-8.4.2.14.2-1, 2014-SR-8.4.2.15.2-1,
      *>    2014-FMT-8.4.1.1.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.14.2 SR1 (Report counters). An output test: the
      *> program must translate and run at 2002 and at 2014, whose SR1
      *> has the same words (§2014:8.4.2.15.2), and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RCTROUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 9(4) SOURCE PAGE-COUNTER.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE PAGE-COUNTER TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE LINE-COUNTER TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
