      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_89-2
      *> rules: [2002-GR-14.5.12.1.5-T14.89,
      *>    2014-GR-14.6.12.1.5-T14.100, GR-14.6.13.1.6-T13.125]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 89 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPGW89.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPGW89.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-E PIC Z9.
       01  WS-A PIC 9 VALUE 1.
       01  WS-B PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES 10 COLUMNS.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN PLUS 1 PIC X(6) VALUE "AAAAAA"
               PRESENT WHEN WS-A = 1.
           05  COLUMN PLUS 1 PIC X(6) VALUE "BBBBBB"
               PRESENT WHEN WS-B = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-PAGE-WIDTH.
       D1-P.
           ADD 1 TO WS-N
           IF FUNCTION EXCEPTION-STATUS = "EC-REPORT-PAGE-WIDTH"
               DISPLAY "DECL PAGE-WIDTH"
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
