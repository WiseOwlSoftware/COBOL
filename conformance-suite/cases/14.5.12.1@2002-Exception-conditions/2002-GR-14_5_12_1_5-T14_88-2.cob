      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_88-2
      *> rules: [2002-GR-14.5.12.1.5-T14.88, 2014-GR-14.6.12.1.5-T14.99,
      *>    GR-14.6.13.1.6-T13.124, GR-13.18.35.4-2,
      *>    2014-GR-13.18.35.3-2, 2002-GR-13.16.33.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 88 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-PAGE-LIMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPGL88.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPGL88.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-E PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 3 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "A".
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "B".
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "C".
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "D".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-PAGE-LIMIT.
       D1-P.
           ADD 1 TO WS-N
           IF FUNCTION EXCEPTION-STATUS = "EC-REPORT-PAGE-LIMIT"
               DISPLAY "DECL PAGE-LIMIT"
           ELSE
               DISPLAY "DECL OTHER"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           DISPLAY "AFTER GENERATE"
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE WS-N TO WS-E
           DISPLAY "COUNT" WS-E
           STOP RUN.
