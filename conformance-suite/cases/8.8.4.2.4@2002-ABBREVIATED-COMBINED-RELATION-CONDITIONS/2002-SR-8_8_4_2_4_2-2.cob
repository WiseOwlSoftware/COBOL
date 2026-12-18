      *>--- conformance-case
      *> id: 2002-SR-8_8_4_2_4_2-2
      *> rules: [2002-SR-8.8.4.2.4.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.4.2 SR2 (Abbreviated combined relation
      *> conditions). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ABBRCOND.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  A PIC 9 VALUE 1.
000600 01  B PIC 9 VALUE 2.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     IF A = 1 OR 2 AND B > 3
001000         DISPLAY "T1"
001100     ELSE
001200         DISPLAY "F1"
001300     END-IF
001400     IF A = 3 OR 1 AND B > 3
001500         DISPLAY "T2"
001600     ELSE
001700         DISPLAY "F2"
001800     END-IF
001900     IF A > 0 AND < 5
002000         DISPLAY "T3"
002100     ELSE
002200         DISPLAY "F3"
002300     END-IF
002400     IF A NOT = 2 AND 3
002500         DISPLAY "T4"
002600     ELSE
002700         DISPLAY "F4"
002800     END-IF
002900     IF (A = 2 OR 1) AND B = 2
003000         DISPLAY "T5"
003100     ELSE
003200         DISPLAY "F5"
003300     END-IF
003400     STOP RUN.
