      *>--- conformance-case
      *> id: GR-13_15_4-1
      *> rules: [GR-13.15.4-1, DOC-A.4.11-1, DOC-A.4.11-3,
      *>    DOC-A.4.11-5, GR-13.18.33.1-p1, 2014-GR-13.15.3-1,
      *>    GR-13.18.33.4-1, 2014-GR-13.18.33.3-1, 2014-GR-13.18.33-p1,
      *>    2014-DOC-A.4.10-3]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.4 GR1 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGTEST.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-NAME PIC X(5) VALUE "ALPHA".
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT.
       01  DET-GRP TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) SOURCE WS-NAME.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(4) VALUE "BETA".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-GRP
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           GENERATE DET-GRP
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
