      *>--- conformance-case
      *> id: 2002-FMT-A_2_5_1
      *> rules: [2002-FMT-A.2.5.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.1 (RECEIVE statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> A.1.2.2 SR4: 'If neither option for specifying the interface
      *> area is used, a level 01 data description entry shall follow
      *> the CD entry.' CD-IN has no 01 entry; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RCVTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  W-FLAG      PIC 9 VALUE 0.
000600 01  W-AREA      PIC X(80).
000700 COMMUNICATION SECTION.
000800 CD  CD-IN FOR INPUT.
000900 01  CD-IN-REC   PIC X(87).
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     IF W-FLAG = 1
001300         RECEIVE CD-IN MESSAGE INTO W-AREA
001400             NO DATA DISPLAY "NO DATA"
001500             WITH DATA DISPLAY "WITH DATA"
001600         END-RECEIVE
001700         DISPLAY "IN THEN"
001800     ELSE
001900         DISPLAY "ELSE BRANCH"
002000     END-IF
002100     DISPLAY "DONE"
002200     STOP RUN.
