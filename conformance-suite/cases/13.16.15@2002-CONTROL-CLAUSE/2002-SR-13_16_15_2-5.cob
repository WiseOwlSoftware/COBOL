      *>--- conformance-case
      *> id: 2002-SR-13_16_15_2-5
      *> rules: [2002-SR-13.16.15.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.15.2 SR5 (CONTROL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR5:
      *> data-name-1 'shall not have a variable-occurrence entry
      *> subordinate'; the fixed OCCURS 2 is permitted. GR3/GR4 make the
      *> footing sums 30 and 5; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLCHK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-GROUP.
           05  WS-KEY  PIC X.
           05  WS-TAB  PIC 9 OCCURS 2 TIMES.
       01  WS-AMT      PIC 99.
       01  WS-OUT      PIC ZZ9.
       01  WS-CF-COUNT PIC 9 VALUE 0.
       01  WS-CNT-E    PIC Z.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-GROUP.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X SOURCE WS-KEY.
           05  COLUMN 3 PIC 99 SOURCE WS-AMT.
       01  CF-GRP TYPE IS CONTROL FOOTING WS-GROUP LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "TOT".
           05  CF-SUM COLUMN 5 PIC 999 SUM WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF-GRP.
       CF-PARA.
           ADD 1 TO WS-CF-COUNT
           MOVE CF-SUM TO WS-OUT
           DISPLAY WS-OUT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO WS-TAB (1)
           MOVE 2 TO WS-TAB (2)
           MOVE "A" TO WS-KEY
           MOVE 10 TO WS-AMT
           GENERATE DET-LINE
           MOVE 20 TO WS-AMT
           GENERATE DET-LINE
           MOVE "B" TO WS-KEY
           MOVE 5 TO WS-AMT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE WS-CF-COUNT TO WS-CNT-E
           DISPLAY "COUNT " WS-CNT-E
           STOP RUN.
