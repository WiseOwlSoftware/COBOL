      *>--- conformance-case
      *> id: GR-14_9_16_4-5
      *> rules: [GR-14.9.16.4-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.16.4 GR5 (GENERATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X VALUE SPACE.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  CH-GRP TYPE CONTROL HEADING WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC XX VALUE "CH".
       01  DE-GRP TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC XX VALUE "DE".
       01  CF-GRP TYPE CONTROL FOOTING WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC XX VALUE "CF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CH SECTION.
           USE BEFORE REPORTING CH-GRP.
       D-CH-P.
           DISPLAY "CH".
       D-DE SECTION.
           USE BEFORE REPORTING DE-GRP.
       D-DE-P.
           DISPLAY "DE".
       D-CF SECTION.
           USE BEFORE REPORTING CF-GRP.
       D-CF-P.
           DISPLAY "CF".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           GENERATE DE-GRP
           MOVE "A" TO WS-KEY
           GENERATE DE-GRP
           MOVE "B" TO WS-KEY
           GENERATE DE-GRP
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
