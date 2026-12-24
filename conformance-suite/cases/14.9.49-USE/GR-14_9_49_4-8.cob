      *>--- conformance-case
      *> id: GR-14_9_49_4-8
      *> rules: [GR-14.9.49.4-8]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.49.4 GR8 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEBREP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "LINE ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BEFORE-DL SECTION.
           USE BEFORE REPORTING DL.
       BEFORE-DL-PARA.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "BEFORE DL " WS-COUNT-E.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           DISPLAY "START"
           GENERATE DL
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "AFTER GENERATE 1 " WS-COUNT-E
           GENERATE DL
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "AFTER GENERATE 2 " WS-COUNT-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
