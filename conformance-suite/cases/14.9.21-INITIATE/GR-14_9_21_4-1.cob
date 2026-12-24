      *>--- conformance-case
      *> id: GR-14_9_21_4-1
      *> rules: [GR-14.9.21.4-1, GR-14.9.21.1-p1, DOC-A.4.11-22]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.21.4 GR1 (INITIATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  AMT  PIC 9(3) VALUE 5.
       01  WS-N PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE AMT.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT COLUMN 1 PIC 9(5) SUM AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           MOVE PAGE-COUNTER OF RPT TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "PAGE " WS-N-E
           MOVE LINE-COUNTER OF RPT TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "LINE " WS-N-E
           MOVE TOT TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "SUM " WS-N-E
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
