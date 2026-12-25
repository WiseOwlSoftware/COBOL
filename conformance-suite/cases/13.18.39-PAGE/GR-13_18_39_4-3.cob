      *>--- conformance-case
      *> id: GR-13_18_39_4-3
      *> rules: [GR-13.18.39.4-3, DOC-A.4.11-4, DOC-A.4.11-13,
      *>    2014-GR-13.18.39.3-3, 2002-GR-13.16.37.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.4 GR3 (PAGE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGDEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-L    PIC 9.
       01  WS-P    PIC 9.
       01  WS-I    PIC 9.
       01  WS-L-E PIC X.
       01  WS-P-E PIC X.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 5 LINES
           HEADING IS 3.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
               GENERATE DET
               MOVE LINE-COUNTER TO WS-L
               MOVE PAGE-COUNTER TO WS-P
               MOVE WS-L TO WS-L-E
               MOVE WS-P TO WS-P-E
               DISPLAY "L" WS-L-E " P" WS-P-E
           END-PERFORM
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
