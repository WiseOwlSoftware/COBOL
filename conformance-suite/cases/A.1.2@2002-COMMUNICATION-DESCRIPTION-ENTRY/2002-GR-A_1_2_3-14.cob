      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-14
      *> rules: [2002-GR-A.1.2.3-14]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR14 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR14: the MCS updates the content of
      *> data-name-11 only as part of the execution of an ACCEPT MESSAGE
      *> COUNT statement; other statements leave it as the program set
      *> it; what the text leaves to the implementor, which this test
      *> does not show: The communication facility of Annex A is an
      *> optional element an implementation may omit, and GR14 speaks of
      *> an MCS. With no MCS no portable program can count queued
      *> messages. The test also DISPLAYs unedited numeric IN-COUNT; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDCOUNT2.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 W-OUT            PIC Z(5)9.
000600 COMMUNICATION SECTION.
000700 CD CD-IN FOR INPUT.
000800 01 CD-IN-REC.
000900    05 IN-QUEUE      PIC X(12).
001000    05 IN-SUB1       PIC X(12).
001100    05 IN-SUB2       PIC X(12).
001200    05 IN-SUB3       PIC X(12).
001300    05 IN-MDATE      PIC 9(6).
001400    05 IN-MTIME      PIC 9(8).
001500    05 IN-SOURCE     PIC X(12).
001600    05 IN-TLEN       PIC 9(4).
001700    05 IN-ENDKEY     PIC X.
001800    05 IN-STATUS     PIC XX.
001900    05 IN-COUNT      PIC 9(6).
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     MOVE "QUEUE1" TO IN-QUEUE
002300     MOVE 7 TO IN-COUNT
002400     MOVE "Q2" TO IN-SUB1
002500     IF IN-COUNT = 7
002600         DISPLAY "UNCHANGED"
002700     ELSE
002800         DISPLAY "CHANGED"
002900     END-IF
003000     MOVE IN-COUNT TO W-OUT
003100     DISPLAY W-OUT
003200     STOP RUN.
