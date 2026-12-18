      *>--- conformance-case
      *> id: 2002-FMT-A_2_5_1
      *> rules: [2002-FMT-A.2.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.1 (RECEIVE statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RCVTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  W-FLAG      PIC 9 VALUE 0.
000600 01  W-AREA      PIC X(80).
000700 COMMUNICATION SECTION.
000800 CD  CD-IN FOR INPUT.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     IF W-FLAG = 1
001200         RECEIVE CD-IN MESSAGE INTO W-AREA
001300             NO DATA DISPLAY "NO DATA"
001400             WITH DATA DISPLAY "WITH DATA"
001500         END-RECEIVE
001600         DISPLAY "IN THEN"
001700     ELSE
001800         DISPLAY "ELSE BRANCH"
001900     END-IF
002000     DISPLAY "DONE"
002100     STOP RUN.
