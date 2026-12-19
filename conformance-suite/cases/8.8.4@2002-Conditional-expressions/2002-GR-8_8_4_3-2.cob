      *>--- conformance-case
      *> id: 2002-GR-8_8_4_3-2
      *> rules: [2002-GR-8.8.4.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.3 GR2 (Conditional expressions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CONDEVAL.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 I PIC 9 VALUE 0.
000600 01 N PIC 99 VALUE 10.
000700 01 K PIC 9 VALUE 0.
       01  I-E PIC X.
       01  K-E PIC X.
000800 PROCEDURE DIVISION.
000900     PERFORM UNTIL I * 2 > N
001000         ADD 1 TO I
001100         IF I = 3
001200             MOVE 4 TO N
001300         END-IF
001400     END-PERFORM
           MOVE I TO I-E
001500     DISPLAY I-E
001600     PERFORM UNTIL FUNCTION MAX(K N) > 5
001700         ADD 2 TO N
001800         ADD 1 TO K
001900     END-PERFORM
           MOVE K TO K-E
002000     DISPLAY K-E
002100     IF NOT (I * 2 > N)
002200         DISPLAY "NOT-TRUE"
002300     ELSE
002400         DISPLAY "NOT-FALSE"
002500     END-IF
002600     STOP RUN.
