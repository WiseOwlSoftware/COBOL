      *>--- conformance-case
      *> id: SR-13_15_3-1
      *> rules: [SR-13.15.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.15.3 SR1 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REP-FILE ASSIGN TO "RGDEMO.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REP-FILE
           REPORT IS SALES-REPORT.
       WORKING-STORAGE SECTION.
       01  WS-ITEM  PIC 9(3) VALUE 0.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       01  WS-ITEM-E PIC ZZ9.
       REPORT SECTION.
       RD  SALES-REPORT.
       01  DETAIL-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE WS-ITEM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REP-FILE
           INITIATE SALES-REPORT
           PERFORM 3 TIMES
               ADD 1 TO WS-ITEM
               GENERATE DETAIL-LINE
               ADD 1 TO WS-COUNT
           END-PERFORM
           TERMINATE SALES-REPORT
           CLOSE REP-FILE
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "GENERATED " WS-COUNT-E
           MOVE WS-ITEM TO WS-ITEM-E
           DISPLAY "LAST ITEM " WS-ITEM-E
           STOP RUN.
