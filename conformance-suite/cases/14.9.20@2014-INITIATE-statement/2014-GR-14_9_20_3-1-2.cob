      *>--- conformance-case
      *> id: 2014-GR-14_9_20_3-1-2
      *> rules: [2014-GR-14.9.20.3-1]
      *> accept: [2014]
      *> requires: [2014-A.4.10, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.20.3 GR1 (INITIATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1SI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "gr1si.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 99    VALUE 60.
       01  WS-P    PIC 9     VALUE 0.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 99 SOURCE WS-N.
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "T".
           05  S1 COLUMN 3 PIC 99 SUM WS-N PRESENT WHEN WS-P = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-SUM-SIZE.
       H-P.
           DISPLAY "SIZE".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRT.
      *> 60 + 60 overflows S1; S1 is absent from the footing, so the
      *> TERMINATE leaves its indicator set (2014 13.18.54.3 GR10).
           INITIATE R.
           GENERATE DL.
           GENERATE DL.
           TERMINATE R.
           MOVE 1 TO WS-P.
           MOVE 5 TO WS-N.
      *> INITIATE unsets it, so the footing prints S1 without a raise.
           INITIATE R.
           GENERATE DL.
           DISPLAY "CYCLE 2".
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
           TERMINATE R.
       >>TURN EC-REPORT-SUM-SIZE CHECKING OFF
      *> Control: an indicator that is set does raise at the footing.
           MOVE 60 TO WS-N.
           INITIATE R.
           GENERATE DL.
           GENERATE DL.
           DISPLAY "CYCLE 3".
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
           TERMINATE R.
           CLOSE PRT.
           DISPLAY "END".
           STOP RUN.
