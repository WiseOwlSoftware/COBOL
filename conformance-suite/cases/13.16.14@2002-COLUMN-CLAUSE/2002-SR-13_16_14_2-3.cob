      *>--- conformance-case
      *> id: 2002-SR-13_16_14_2-3
      *> rules: [2002-SR-13.16.14.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.2 SR3 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR3:
      *> COLUMN only in an elementary entry with or subordinate to a
      *> LINE clause. Both forms are used validly, but line 34 DISPLAYs
      *> WS-CNT, an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. COLRULE.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO "RPTOUT".
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  RPT-FILE
001000     REPORT IS RPT.
001100 WORKING-STORAGE SECTION.
001200 01  WS-NAME  PIC X(5) VALUE "ALPHA".
001300 01  WS-AMT   PIC 9(3) VALUE 12.
001400 01  WS-CNT   PIC 9    VALUE 0.
001500 01  WS-CNT-ED PIC Z.
001600 REPORT SECTION.
001700 RD  RPT
001800     PAGE LIMIT 20 LINES.
001900 01  DET TYPE DETAIL LINE PLUS 1.
002000     05  COLUMN 1  PIC X(5) SOURCE WS-NAME.
002100     05  COLUMN 10 PIC 9(3) SOURCE WS-AMT.
002200 01  DET2 TYPE DETAIL.
002300     05  LINE PLUS 1.
002400         10  COLUMN 1 PIC X(3) VALUE "ABC".
002500 PROCEDURE DIVISION.
002600 MAIN-PARA.
002700     OPEN OUTPUT RPT-FILE
002800     INITIATE RPT
002900     GENERATE DET
003000     ADD 1 TO WS-CNT
003100     GENERATE DET2
003200     ADD 1 TO WS-CNT
003300     TERMINATE RPT
003400     CLOSE RPT-FILE
003500     MOVE WS-CNT TO WS-CNT-ED
003600     DISPLAY "GENERATED " WS-CNT-ED
003700     STOP RUN.
