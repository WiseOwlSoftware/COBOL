      *>--- conformance-case
      *> id: GR-13_18_38_4-13
      *> rules: [GR-13.18.38.4-13, 2014-GR-13.18.38.3-13]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR13 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWOCCDEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOCC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-N      PIC 9 VALUE 0.
       01  WS-LC1    PIC 99 VALUE 0.
       01  WS-LC2    PIC 99 VALUE 0.
       01  WS-LC3    PIC 99 VALUE 0.
       01  WS-DIFF   PIC 9 VALUE 0.
       01  WS-DIFF-E PIC X.
       REPORT SECTION.
       RD  RPT1
           PAGE LIMIT IS 60 LINES
           FIRST DETAIL 5
           LAST DETAIL 55.
       01  DET-GRP TYPE DETAIL.
           05  LINE PLUS 1 OCCURS 1 TO 3 DEPENDING ON WS-N.
               10  COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           MOVE 2 TO WS-N
           GENERATE DET-GRP
           MOVE LINE-COUNTER TO WS-LC1
           MOVE 1 TO WS-N
           GENERATE DET-GRP
           MOVE LINE-COUNTER TO WS-LC2
           MOVE 3 TO WS-N
           GENERATE DET-GRP
           MOVE LINE-COUNTER TO WS-LC3
           TERMINATE RPT1
           CLOSE RPT-FILE
           COMPUTE WS-DIFF = WS-LC2 - WS-LC1
           MOVE WS-DIFF TO WS-DIFF-E
           DISPLAY WS-DIFF-E
           COMPUTE WS-DIFF = WS-LC3 - WS-LC2
           MOVE WS-DIFF TO WS-DIFF-E
           DISPLAY WS-DIFF-E
           STOP RUN.
