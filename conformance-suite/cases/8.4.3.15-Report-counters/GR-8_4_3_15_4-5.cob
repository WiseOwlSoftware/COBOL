      *>--- conformance-case
      *> id: GR-8_4_3_15_4-5
      *> rules: [GR-8.4.3.15.4-5, 2014-GR-8.4.2.15.3-5]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.15.4 GR5 (Report counters). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSUPP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-SUP PIC X VALUE "N".
       01  WS-LC  PIC 9(4) VALUE 0.
       01  WS-PC  PIC 9(4) VALUE 0.
       01  WS-N   PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 30 LINES.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DTL.
       D1-P.
           IF WS-SUP = "Y"
              SUPPRESS PRINTING
           END-IF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M1.
           OPEN OUTPUT RFILE
           INITIATE RPT
           MOVE 1 TO WS-N
           GENERATE DTL
           MOVE LINE-COUNTER TO WS-LC
           MOVE PAGE-COUNTER TO WS-PC
           MOVE "Y" TO WS-SUP
           MOVE 2 TO WS-N
           GENERATE DTL
           IF LINE-COUNTER = WS-LC
              DISPLAY "LINE-COUNTER UNCHANGED"
           ELSE
              DISPLAY "LINE-COUNTER CHANGED"
           END-IF
           IF PAGE-COUNTER = WS-PC
              DISPLAY "PAGE-COUNTER UNCHANGED"
           ELSE
              DISPLAY "PAGE-COUNTER CHANGED"
           END-IF
           MOVE "N" TO WS-SUP
           MOVE 3 TO WS-N
           GENERATE DTL
           IF LINE-COUNTER > WS-LC
              DISPLAY "LINE-COUNTER ADVANCED"
           ELSE
              DISPLAY "LINE-COUNTER NOT ADVANCED"
           END-IF
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
