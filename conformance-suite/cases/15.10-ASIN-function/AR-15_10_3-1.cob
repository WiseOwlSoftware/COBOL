      *>--- conformance-case
      *> id: AR-15_10_3-1
      *> rules: [AR-15.10.3-1, RV-15.6-T21.4, RV-15.10.1-p2,
      *>    2014-RV-15.6-T22.4, 2014-AR-15.10.2-1, 2014-AR-15.10.2-2,
      *>    2014-RV-15.10.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.10.3 AR1 (ASIN function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ASINTST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NUM PIC S9V9 VALUE -1.0.
000600 01 WS-ZERO PIC 9 VALUE 0.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     IF FUNCTION ASIN(WS-ZERO) = 0
001000         DISPLAY "ASIN ZERO OK"
001100     ELSE
001200         DISPLAY "ASIN ZERO BAD"
001300     END-IF
001400     IF FUNCTION ASIN(1) > 1.57 AND FUNCTION ASIN(1) < 1.58
001500         DISPLAY "ASIN ONE OK"
001600     ELSE
001700         DISPLAY "ASIN ONE BAD"
001800     END-IF
001900     IF FUNCTION ASIN(WS-NUM) < -1.57
002000        AND FUNCTION ASIN(WS-NUM) > -1.58
002100         DISPLAY "ASIN MINUS ONE OK"
002200     ELSE
002300         DISPLAY "ASIN MINUS ONE BAD"
002400     END-IF
002500     STOP RUN.
