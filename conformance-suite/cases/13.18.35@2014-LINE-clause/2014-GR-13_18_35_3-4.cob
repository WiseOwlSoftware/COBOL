      *>--- conformance-case
      *> id: 2014-GR-13_18_35_3-4
      *> rules: [2014-GR-13.18.35.3-4]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.35.3 GR4 (LINE clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R33OUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R33OUT.TXT".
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
       01  T1 TYPE DE.
           02  OCCURS 4 TIMES.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X VALUE "T".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           PERFORM 6 TIMES GENERATE F1 END-PERFORM.
           PERFORM SHOW.
           GENERATE T1. PERFORM SHOW.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
       SHOW.
           MOVE PAGE-COUNTER TO WS-PC-E.
           MOVE LINE-COUNTER TO WS-LC-E.
           DISPLAY "P" WS-PC-E " L" WS-LC-E.
