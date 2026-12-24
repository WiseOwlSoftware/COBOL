      *>--- conformance-case
      *> id: 2014-GR-13_18_37_3-4-3
      *> rules: [2014-GR-13.18.37.3-4]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.37.3 GR4 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGGR4A3SECONDADVANCE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ng43.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 9.
       01  WS-LC PIC 99.
       01  WS-PC-E PIC 9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 10 FOOTING 12.
       01  D1 TYPE DE NEXT GROUP 9.
           02  LINE 10.
               03  COLUMN 1 PIC X VALUE "A".
       01  D2 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "B".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1. PERFORM SHOW.
           GENERATE D2. PERFORM SHOW.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
       SHOW.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "P" WS-PC-E " L" WS-LC-E.
