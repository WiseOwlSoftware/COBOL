      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_90
      *> rules: [2002-GR-14.5.12.1.5-T14.90]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 90 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: SUM GR4 (settled audit): EC-REPORT-SUM-SIZE is set
      *> when the overflowed sum counter is presented, at TERMINATE's
      *> CONTROL FOOTING FINAL, not at GENERATE; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 >>TURN EC-REPORT-SUM-SIZE CHECKING ON
000200 IDENTIFICATION DIVISION.
000300 PROGRAM-ID. RSUM.
000400 ENVIRONMENT DIVISION.
000500 INPUT-OUTPUT SECTION.
000600 FILE-CONTROL.
000700     SELECT RPT-FILE ASSIGN TO "RSUM.OUT".
000800 DATA DIVISION.
000900 FILE SECTION.
001000 FD  RPT-FILE REPORT IS RPT.
001100 WORKING-STORAGE SECTION.
001200 01  WS-AMT PIC 9.
001300 REPORT SECTION.
001400 RD  RPT CONTROL IS FINAL.
001500 01  DET TYPE DETAIL LINE PLUS 1.
001600     05 COLUMN 1 PIC 9 SOURCE WS-AMT.
001700 01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
001800     05 TOT COLUMN 1 PIC 9 SUM WS-AMT.
001900 PROCEDURE DIVISION.
002000     OPEN OUTPUT RPT-FILE
002100     INITIATE RPT
002200     MOVE 5 TO WS-AMT
002300     GENERATE DET
002400     DISPLAY "BEFORE"
002500     MOVE 6 TO WS-AMT
002600     GENERATE DET
002700     DISPLAY "AFTER"
002800     TERMINATE RPT
002900     DISPLAY "NOT REACHED"
003000     CLOSE RPT-FILE
003100     STOP RUN.
