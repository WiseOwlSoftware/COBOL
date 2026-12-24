      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_82-2
      *> rules: [2002-GR-14.5.12.1.5-T14.82, 2014-GR-14.6.12.1.5-T14.93]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 82 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EC-REPORT-COLUMN-OVERLAP (NF), 13.16.14.3 GR4: two overlapping
      *> items each under a different PRESENT WHEN (so SR 13.16.14.2 8a is
      *> met) are both present when GENERATE runs; the exception is set.
       >>TURN EC-REPORT-COLUMN-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCOL2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RCOL2.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  FLAG-A PIC 9 VALUE 1.
       01  FLAG-B PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPT.
       01  DETL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO"
              PRESENT WHEN FLAG-A = 1.
           05 COLUMN 3 PIC X(5) VALUE "WORLD"
              PRESENT WHEN FLAG-B = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-COLUMN-OVERLAP.
       ERR-P.
           DISPLAY "OVERLAP".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 0 TO FLAG-B
           GENERATE DETL
           DISPLAY "NO OVERLAP"
           MOVE 1 TO FLAG-B
           GENERATE DETL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
