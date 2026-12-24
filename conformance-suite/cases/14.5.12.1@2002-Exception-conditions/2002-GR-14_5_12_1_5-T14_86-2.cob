      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_86-2
      *> rules: [2002-GR-14.5.12.1.5-T14.86, 2014-GR-14.6.12.1.5-T14.97]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 86 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLOV86.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RLOV86.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-E PIC Z9.
       01  WS-A PIC 9 VALUE 1.
       01  WS-B PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE NUMBER IS 5 PRESENT WHEN WS-A = 1.
               10  COLUMN 1 PIC X(1) VALUE "A".
           05  LINE NUMBER IS 5 PRESENT WHEN WS-B = 1.
               10  COLUMN 3 PIC X(1) VALUE "B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-LINE-OVERLAP.
       D1-P.
           ADD 1 TO WS-N
           IF FUNCTION EXCEPTION-STATUS = "EC-REPORT-LINE-OVERLAP"
               DISPLAY "DECL LINE-OVERLAP"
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
