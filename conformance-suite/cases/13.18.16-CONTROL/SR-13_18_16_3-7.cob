      *>--- conformance-case
      *> id: SR-13_18_16_3-7
      *> rules: [SR-13.18.16.3-7]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.16.3 SR7 (CONTROL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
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
           DISPLAY "FOOTING " FOOT-COUNT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           GENERATE DET-LINE
           ADD 1 TO GEN-COUNT
           DISPLAY "GEN " GEN-COUNT
           GENERATE DET-LINE
           ADD 1 TO GEN-COUNT
           DISPLAY "GEN " GEN-COUNT
           MOVE "B" TO WS-KEY
           GENERATE DET-LINE
           ADD 1 TO GEN-COUNT
           DISPLAY "GEN " GEN-COUNT
           TERMINATE RPT
           CLOSE REPORT-FILE
           DISPLAY "DONE"
           STOP RUN.
