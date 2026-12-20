      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-11
      *> rules: [2002-GR-A.1.2.3-11]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR11 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDLEN.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 BUF PIC X(80).
000600 COMMUNICATION SECTION.
000700 CD CD-IN FOR INPUT
000800     SYMBOLIC QUEUE IS IN-QUEUE
000900     TEXT LENGTH IS TXT-LEN.
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     MOVE "QUEUE1" TO IN-QUEUE
001300     MOVE 0 TO TXT-LEN
001400     RECEIVE CD-IN MESSAGE INTO BUF
001500         NO DATA MOVE 0 TO TXT-LEN
001600     END-RECEIVE
001700     IF TXT-LEN NOT > 80
001800         DISPLAY "LEN-OK"
001900     ELSE
002000         DISPLAY "LEN-BAD"
002100     END-IF
002200     STOP RUN.
