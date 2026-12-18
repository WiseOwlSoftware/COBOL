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
      *> from the audit's draft, confirmed by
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
001000     DISPLAY WS-BOOL
001100     IF WS-BOOL = B"1011"
001200         DISPLAY "EQUAL"
001300     ELSE
001400         DISPLAY "NOT EQUAL"
001500     END-IF
001600     MOVE B"0" TO WS-ONE
001700     DISPLAY WS-ONE
001800     IF WS-ONE = B"1"
001900         DISPLAY "WRONG"
002000     ELSE
002100         DISPLAY "ZERO OK"
002200     END-IF
002300     STOP RUN.
