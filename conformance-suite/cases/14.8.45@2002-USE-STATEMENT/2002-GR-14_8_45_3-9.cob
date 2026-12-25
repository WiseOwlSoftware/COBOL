      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-9
      *> rules: [2002-GR-14.8.45.3-9, 2014-GR-14.9.45.3-9,
      *>    2014-GR-14.9.45.3-8, GR-14.9.49.4-9]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.45.3 GR9 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BRGR9.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "brgr9.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT
           REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-KEY  PIC 9 VALUE 1.
       01 N       PIC 9 VALUE 0.
       01 NE      PIC X.
       01 P2      PIC Z9.
       01 L2      PIC Z9.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 4 LINES CONTROL IS WS-KEY.
       01 DET-1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC 9 SOURCE IS WS-KEY.
       01 CF-1 TYPE CF WS-KEY LINE PLUS 1.
           03 COLUMN 1 PIC X(2) VALUE "CF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-DE SECTION. USE BEFORE REPORTING DET-1.
       BR-DE-P.
           ADD 1 TO N
           MOVE PAGE-COUNTER TO P2
           MOVE LINE-COUNTER TO L2
           MOVE N TO NE
           DISPLAY "DE " NE " " P2 " " L2.
       BR-CF SECTION. USE BEFORE REPORTING CF-1.
       BR-CF-P.
           MOVE PAGE-COUNTER TO P2
           MOVE LINE-COUNTER TO L2
           DISPLAY "CF " P2 " " L2.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           GENERATE DET-1.
           GENERATE DET-1.
           GENERATE DET-1.
           GENERATE DET-1.
           MOVE 2 TO WS-KEY.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
