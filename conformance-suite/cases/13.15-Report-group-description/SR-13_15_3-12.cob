      *>--- conformance-case
      *> id: SR-13_15_3-12
      *> rules: [SR-13.15.3-12]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.15.3 SR12 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT     PIC 9(3) VALUE 0.
       01  WS-OUT     PIC 9(4) VALUE 0.
       01  WS-OUT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT COLUMN 1 PIC 9(4) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE 12 TO WS-AMT
           GENERATE DET
           MOVE 30 TO WS-AMT
           GENERATE DET
           MOVE 5 TO WS-AMT
           GENERATE DET
           MOVE TOT TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
