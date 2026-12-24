      *>--- conformance-case
      *> id: SR-13_18_16_3-7
      *> rules: [SR-13.18.16.3-7, 2014-SR-13.18.16.2-7]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The rule is §2014:13.18.16.2 SR7 at 2014.
      *> §2023:13.18.16.3 SR7 (CONTROL clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-CTL.
           05  WS-KEY      PIC X.
       01  FOOT-COUNT      PIC 9 VALUE 0.
       01  GEN-COUNT       PIC 9 VALUE 0.
       01  FOOT-COUNT-E PIC X.
       01  GEN-COUNT-E PIC X.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-CTL.
       01  DET-LINE TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1    PIC X SOURCE WS-KEY.
       01  CF-GRP TYPE CONTROL FOOTING WS-CTL LINE PLUS 1.
           05  COLUMN 1    PIC X(5) VALUE "BREAK".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF-GRP.
       CF-PARA.
           ADD 1 TO FOOT-COUNT
           MOVE FOOT-COUNT TO FOOT-COUNT-E
           DISPLAY "FOOTING " FOOT-COUNT-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           GENERATE DET-LINE
           ADD 1 TO GEN-COUNT
           MOVE GEN-COUNT TO GEN-COUNT-E
           DISPLAY "GEN " GEN-COUNT-E
           GENERATE DET-LINE
           ADD 1 TO GEN-COUNT
           MOVE GEN-COUNT TO GEN-COUNT-E
           DISPLAY "GEN " GEN-COUNT-E
           MOVE "B" TO WS-KEY
           GENERATE DET-LINE
           ADD 1 TO GEN-COUNT
           MOVE GEN-COUNT TO GEN-COUNT-E
           DISPLAY "GEN " GEN-COUNT-E
           TERMINATE RPT
           CLOSE REPORT-FILE
           DISPLAY "DONE"
           STOP RUN.
