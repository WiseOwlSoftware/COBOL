      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-4
      *> rules: [2002-GR-13.16.33.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.3 GR4 (LINE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: b) If
      *> integer-1 is greater than LINE-COUNTER, the page fit is
      *> declared successful; otherwise the page fit is declared
      *> unsuccessful; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PGFIT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO "RPTOUT".
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  RPT-FILE REPORT IS RPT.
001000 WORKING-STORAGE SECTION.
001100 01  WS-PC PIC 99.
001200 01  WS-LC PIC 99.
001250 01  WS-PCX PIC XX.
001260 01  WS-LCX PIC XX.
001300 REPORT SECTION.
001400 RD  RPT PAGE LIMIT IS 20 LINES.
001500 01  DA TYPE IS DETAIL LINE NUMBER IS 5.
001600     05 COLUMN 1 PIC X(5) VALUE "AAAAA".
001700 01  DB TYPE IS DETAIL LINE NUMBER IS PLUS 2.
001800     05 COLUMN 1 PIC X(5) VALUE "BBBBB".
001900 PROCEDURE DIVISION.
002000 MAIN-PARA.
002100     OPEN OUTPUT RPT-FILE
002200     INITIATE RPT
002300     GENERATE DA
002400     PERFORM SHOW-IT
002500     GENERATE DB
002600     PERFORM SHOW-IT
002700     GENERATE DA
002800     PERFORM SHOW-IT
002900     GENERATE DA
003000     PERFORM SHOW-IT
003100     TERMINATE RPT
003200     CLOSE RPT-FILE
003300     STOP RUN.
003400 SHOW-IT.
003500     MOVE PAGE-COUNTER TO WS-PC
003600     MOVE LINE-COUNTER TO WS-LC
003650     MOVE WS-PC TO WS-PCX
003660     MOVE WS-LC TO WS-LCX
003700     DISPLAY "P" WS-PCX " L" WS-LCX.
