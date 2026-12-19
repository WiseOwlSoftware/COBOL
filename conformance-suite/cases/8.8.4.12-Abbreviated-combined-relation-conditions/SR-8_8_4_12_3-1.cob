      *>--- conformance-case
      *> id: SR-8_8_4_12_3-1
      *> rules: [SR-8.8.4.12.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.12.3 SR1 (Abbreviated combined relation
      *> conditions). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ABBRCOND.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 A PIC 9(2) VALUE 5.
000600 01 B PIC X(3) VALUE "DEF".
000700 PROCEDURE DIVISION.
000800     IF A > 3 AND < 10
000900         DISPLAY "IN RANGE"
001000     ELSE
001100         DISPLAY "OUT RANGE"
001200     END-IF
001300     IF A = 1 OR 2 OR 5
001400         DISPLAY "MATCH"
001500     ELSE
001600         DISPLAY "NO MATCH"
001700     END-IF
001800     IF A > 6 OR < 2
001900         DISPLAY "OUTSIDE"
002000     ELSE
002100         DISPLAY "INSIDE"
002200     END-IF
002300     IF B = "ABC" OR "DEF"
002400         DISPLAY "ALNUM MATCH"
002500     ELSE
002600         DISPLAY "ALNUM NO MATCH"
002700     END-IF
002800     STOP RUN.
