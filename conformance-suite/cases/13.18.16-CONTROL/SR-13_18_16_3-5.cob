      *>--- conformance-case
      *> id: SR-13_18_16_3-5
      *> rules: [SR-13.18.16.3-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.16.3 SR5 (CONTROL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY.
           05 WS-K PIC X OCCURS 2 TIMES.
       01  WS-N    PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY.
       01  CH-GRP TYPE CONTROL HEADING WS-KEY.
           03 LINE PLUS 1.
              05 COLUMN 1 PIC X(2) SOURCE WS-KEY.
       01  DET TYPE DETAIL.
           03 LINE PLUS 1.
              05 COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CH-DECL SECTION.
           USE BEFORE REPORTING CH-GRP.
       CH-PARA.
           DISPLAY "CH " WS-KEY.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "AB" TO WS-KEY
           MOVE 1 TO WS-N
           GENERATE DET
           MOVE 2 TO WS-N
           GENERATE DET
           MOVE "CD" TO WS-KEY
           MOVE 3 TO WS-N
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
