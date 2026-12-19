      *>--- conformance-case
      *> id: SR-13_4_5_3-8
      *> rules: [SR-13.4.5.3-8]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.5.3 SR8 (File description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RPTFD.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO "RPTOUT"
000700         FILE STATUS IS WS-STAT.
000800 DATA DIVISION.
000900 FILE SECTION.
001000 FD  RPT-FILE
001100     REPORT IS SALES-RPT.
001200 WORKING-STORAGE SECTION.
001300 01  WS-STAT PIC XX.
001400 01  WS-AMT  PIC 9(3) VALUE 0.
001500 REPORT SECTION.
001600 RD  SALES-RPT.
001700 01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
001800     05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
001900 PROCEDURE DIVISION.
002000     OPEN OUTPUT RPT-FILE
002100     DISPLAY "OPEN " WS-STAT
002200     INITIATE SALES-RPT
002300     MOVE 5 TO WS-AMT
002400     GENERATE DETAIL-LINE
002500     TERMINATE SALES-RPT
002600     CLOSE RPT-FILE
002700     DISPLAY "CLOSE " WS-STAT
002800     STOP RUN.
