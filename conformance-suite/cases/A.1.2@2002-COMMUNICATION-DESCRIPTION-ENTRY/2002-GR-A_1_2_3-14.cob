      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-14
      *> rules: [2002-GR-A.1.2.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR14 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDCOUNT2.
000300 DATA DIVISION.
000400 COMMUNICATION SECTION.
000500 CD CD-IN FOR INPUT.
000600 01 CD-IN-REC.
000700    05 IN-QUEUE      PIC X(12).
000800    05 IN-SUB1       PIC X(12).
000900    05 IN-SUB2       PIC X(12).
001000    05 IN-SUB3       PIC X(12).
001100    05 IN-MDATE      PIC 9(6).
001200    05 IN-MTIME      PIC 9(8).
001300    05 IN-SOURCE     PIC X(12).
001400    05 IN-TLEN       PIC 9(4).
001500    05 IN-ENDKEY     PIC X.
001600    05 IN-STATUS     PIC XX.
001700    05 IN-COUNT      PIC 9(6).
001800 WORKING-STORAGE SECTION.
001900 01 W-SAVE           PIC 9(6).
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     MOVE "QUEUE1" TO IN-QUEUE
002300     MOVE 7 TO IN-COUNT
002400     MOVE IN-COUNT TO W-SAVE
002500     MOVE "Q2" TO IN-SUB1
002600     IF IN-COUNT = W-SAVE
002700         DISPLAY "UNCHANGED"
002800     ELSE
002900         DISPLAY "CHANGED"
003000     END-IF
003100     DISPLAY IN-COUNT
003200     STOP RUN.
