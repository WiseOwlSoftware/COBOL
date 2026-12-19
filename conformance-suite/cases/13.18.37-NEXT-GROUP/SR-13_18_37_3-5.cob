      *>--- conformance-case
      *> id: SR-13_18_37_3-5
      *> rules: [SR-13.18.37.3-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.37.3 SR5 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXTGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REP-FILE ASSIGN TO "REPOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REP-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-P PIC 9.
       01  WS-P-E PIC X.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 50
           FOOTING 55.
       01  DET TYPE IS DETAIL
           LINE PLUS 1
           NEXT GROUP IS NEXT PAGE.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REP-FILE
           INITIATE RPT
           GENERATE DET
           MOVE PAGE-COUNTER TO WS-P
           MOVE WS-P TO WS-P-E
           DISPLAY "PAGE " WS-P-E
           GENERATE DET
           MOVE PAGE-COUNTER TO WS-P
           MOVE WS-P TO WS-P-E
           DISPLAY "PAGE " WS-P-E
           TERMINATE RPT
           CLOSE REP-FILE
           STOP RUN.
