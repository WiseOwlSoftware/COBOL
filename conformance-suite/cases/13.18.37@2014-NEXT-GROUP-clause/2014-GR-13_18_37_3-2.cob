      *>--- conformance-case
      *> id: 2014-GR-13_18_37_3-2
      *> rules: [2014-GR-13.18.37.3-2]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.37.3 GR2 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R33DUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R33DUM.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 7.
       01  WS-PC-E PIC 9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 10 FOOTING 12.
       01  F1 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "F".
       01  Z1 TYPE DE NEXT GROUP PLUS 3.
           02  PIC 9 SOURCE WS-A.
       01  Z2 TYPE DE NEXT GROUP NEXT PAGE.
           02  PIC 9 SOURCE WS-A.
       01  N1 TYPE DE NEXT GROUP PLUS 3.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE F1. PERFORM SHOW.
           GENERATE Z1. PERFORM SHOW.
           GENERATE Z2. PERFORM SHOW.
           GENERATE F1. PERFORM SHOW.
           GENERATE N1. PERFORM SHOW.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
       SHOW.
           MOVE PAGE-COUNTER TO WS-PC-E.
           MOVE LINE-COUNTER TO WS-LC-E.
           DISPLAY "P" WS-PC-E " L" WS-LC-E.
