      *>--- conformance-case
      *> id: GR-14_9_16_4-3
      *> rules: [GR-14.9.16.4-3, DOC-A.4.11-21]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.16.4 GR3 (GENERATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY     PIC X VALUE SPACE.
       01  WS-LAST    PIC X VALUE SPACE.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE WS-KEY.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X SOURCE WS-KEY.
       01  CF-KEY TYPE CONTROL FOOTING WS-KEY LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "TOTAL".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SEC SECTION.
           USE BEFORE REPORTING CF-KEY.
       CF-PARA.
           DISPLAY "FOOTING " WS-LAST.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           GENERATE DET
           MOVE WS-KEY TO WS-LAST
           MOVE "A" TO WS-KEY
           GENERATE DET
           MOVE WS-KEY TO WS-LAST
           MOVE "B" TO WS-KEY
           GENERATE DET
           MOVE WS-KEY TO WS-LAST
           MOVE "B" TO WS-KEY
           GENERATE DET
           MOVE WS-KEY TO WS-LAST
           MOVE "C" TO WS-KEY
           GENERATE DET
           MOVE WS-KEY TO WS-LAST
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
