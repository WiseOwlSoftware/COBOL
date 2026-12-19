      *>--- conformance-case
      *> id: 2002-GR-8_5_2_4-1
      *> rules: [2002-GR-8.5.2.4-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.4 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: Portability rule: never
      *> DISPLAY a boolean item. Boolean comparison is bit-by-bit; a
      *> boolean MOVE left-justifies and pads with zero bits on the
      *> right; by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. BOOLPIC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-BOOL PIC 1(4) VALUE B"0000".
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     IF WS-BOOL = B"0000"
000900         DISPLAY "INIT OK"
001000     ELSE
001100         DISPLAY "INIT BAD"
001200     END-IF
001300     MOVE B"1010" TO WS-BOOL
001400     IF WS-BOOL = B"1010"
001500         DISPLAY "MOVE OK"
001600     ELSE
001700         DISPLAY "MOVE BAD"
001800     END-IF
001900     MOVE B"11" TO WS-BOOL
002000     IF WS-BOOL = B"1100"
002100         DISPLAY "PAD OK"
002200     ELSE
002300         DISPLAY "PAD BAD"
002400     END-IF
002500     STOP RUN.
