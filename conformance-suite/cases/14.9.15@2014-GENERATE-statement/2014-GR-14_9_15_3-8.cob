      *>--- conformance-case
      *> id: 2014-GR-14_9_15_3-8
      *> rules: [2014-GR-14.9.15.3-8]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.15.3 GR8 (GENERATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR8LINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRO ASSIGN TO "gr8line.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRO REPORT IS R-O.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 9     VALUE 2.
       01  LC      PIC Z9.
       REPORT SECTION.
       RD  R-O PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  DET-O TYPE DE.
           02  LINE 5 PRESENT WHEN WS-K > 0.
               03  COLUMN 1 PIC X(2) VALUE "O5".
           02  LINE 3 PRESENT WHEN WS-K > 1.
               03  COLUMN 1 PIC X(2) VALUE "O3".
           02  LINE 9 PRESENT WHEN WS-K > 0.
               03  COLUMN 1 PIC X(2) VALUE "O9".
       PROCEDURE DIVISION.
       DECLARATIVES.
       OV SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-LINE-OVERLAP.
       OV-P.
           DISPLAY "OVERLAP".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRO.
           INITIATE R-O.
           GENERATE DET-O.
           MOVE LINE-COUNTER IN R-O TO LC.
           DISPLAY "LC=" LC.
           TERMINATE R-O.
           CLOSE PRO.
           STOP RUN.
