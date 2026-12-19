      *>--- conformance-case
      *> id: SR-13_15_3-9
      *> rules: [SR-13.15.3-9]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.15.3 SR9 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCOL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-PC PIC 99.
       01  WS-LC-E PIC Z9.
       01  WS-PC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 10 LINES.
       01  DET TYPE DETAIL.
           05 LINE 2.
              10 COLUMN 1 PIC X(5) VALUE "HELLO".
              10 COLUMN 7 PIC X(5) VALUE "WORLD".
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER TO WS-LC
           MOVE PAGE-COUNTER TO WS-PC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY WS-PC-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
