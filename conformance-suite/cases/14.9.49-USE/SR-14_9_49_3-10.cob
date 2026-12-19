      *>--- conformance-case
      *> id: SR-14_9_49_3-10
      *> rules: [SR-14.9.49.3-10]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.49.3 SR10 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEREP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "USEREP.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-CNT PIC 9 VALUE 0.
       01  WS-TXT PIC X(5) VALUE "LINE".
       01  WS-CNT-E PIC X.
       REPORT SECTION.
       RD  RPT.
       01  DETL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) SOURCE WS-TXT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BEFORE-DETL SECTION.
           USE BEFORE REPORTING DETL.
       BEFORE-DETL-PARA.
           ADD 1 TO WS-CNT
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "BEFORE " WS-CNT-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETL
           GENERATE DETL
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "DONE " WS-CNT-E
           STOP RUN.
