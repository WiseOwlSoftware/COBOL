      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_3_2-2
      *> rules: [2002-SR-8.3.1.2.3.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.2 SR2 (Boolean literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Boolean-character-1 shall be a boolean character, '0' or '1'.
      *> The test DISPLAYs boolean items WS-BOOL and WS-ONE, which the
      *> suite's portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. BOOLLIT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-BOOL PIC 1(4) USAGE DISPLAY.
000600 01 WS-ONE PIC 1 USAGE DISPLAY.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     MOVE B"1011" TO WS-BOOL
001000     IF WS-BOOL = B"1011"
001100         DISPLAY "EQUAL"
001200     ELSE
001300         DISPLAY "NOT EQUAL"
001400     END-IF
001500     IF WS-BOOL = B"0011"
001600         DISPLAY "WRONG 1"
001700     ELSE
001800         DISPLAY "DISTINCT OK"
001900     END-IF
002000     MOVE B"0" TO WS-ONE
002100     IF WS-ONE = B"1"
002200         DISPLAY "WRONG 2"
002300     ELSE
002400         DISPLAY "ZERO OK"
002500     END-IF
002600     STOP RUN.
