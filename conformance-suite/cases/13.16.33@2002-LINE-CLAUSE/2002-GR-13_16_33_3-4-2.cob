      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-4-2
      *> rules: [2002-GR-13.16.33.3-4, 2014-GR-13.18.35.3-2,
      *>    2014-GR-13.18.35.3-4, 2014-GR-13.18.41.3-3,
      *>    2014-GR-13.8.4-p1, 2002-GR-13.7.4-p1, GR-13.18.41.4-3,
      *>    2002-GR-13.16.33.3-2, GR-13.18.35.4-2, GR-13.8.5-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.3 GR4 (LINE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGFITC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PGFITC.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N  PIC 9 VALUE 3.
       01  WS-F  PIC X VALUE "N".
       01  WS-PC PIC 99.
       01  WS-LC PIC 99.
       01  WS-PCX PIC XX.
       01  WS-LCX PIC XX.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 1
           LAST DETAIL 10.
       01  DET TYPE DETAIL.
           05  LINE PLUS 1 OCCURS 1 TO 5 TIMES DEPENDING ON WS-N.
               10  COLUMN 1 PIC X VALUE "R".
       01  DET2 TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X VALUE "A".
           05  LINE PLUS 1 PRESENT WHEN WS-F = "Y".
               10  COLUMN 1 PIC X VALUE "B".
           05  LINE PLUS 1 PRESENT WHEN WS-F = "Y".
               10  COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           PERFORM SHOW-IT
           GENERATE DET
           PERFORM SHOW-IT
           GENERATE DET
           PERFORM SHOW-IT
           MOVE 1 TO WS-N
           GENERATE DET
           PERFORM SHOW-IT
           MOVE 2 TO WS-N
           GENERATE DET
           PERFORM SHOW-IT
           MOVE 7 TO WS-N
           GENERATE DET
           PERFORM SHOW-IT
           MOVE 0 TO WS-N
           GENERATE DET
           PERFORM SHOW-IT
           MOVE 4 TO WS-N
           GENERATE DET
           PERFORM SHOW-IT
           MOVE "N" TO WS-F
           GENERATE DET2
           PERFORM SHOW-IT
           MOVE "Y" TO WS-F
           GENERATE DET2
           PERFORM SHOW-IT
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
       SHOW-IT.
           MOVE PAGE-COUNTER TO WS-PC
           MOVE LINE-COUNTER TO WS-LC
           MOVE WS-PC TO WS-PCX
           MOVE WS-LC TO WS-LCX
           DISPLAY "P" WS-PCX " L" WS-LCX.
