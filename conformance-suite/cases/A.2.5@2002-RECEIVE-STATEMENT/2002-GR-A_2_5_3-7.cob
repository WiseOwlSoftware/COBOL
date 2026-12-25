      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-7
      *> rules: [2002-GR-A.2.5.3-7, 2002-FMT-A.2.5.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR7 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Without an implementor-defined MCS and preloaded queue
      *> contents, how can a conforming program observe that one RECEIVE
      *> returns at most one message or segment, or that a segment waits
      *> for the whole message? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RCVMSG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-MSG PIC X(80) VALUE SPACES.
000600 01 WS-DO-RECEIVE PIC X VALUE "N".
000700 COMMUNICATION SECTION.
000800 CD CD-IN FOR INPUT
000900     SYMBOLIC QUEUE IS IN-QUEUE
001000     MESSAGE COUNT IS IN-COUNT
001100     TEXT LENGTH IS IN-LEN
001200     END KEY IS IN-END
001300     STATUS KEY IS IN-STATUS.
001400 PROCEDURE DIVISION.
001500 MAIN-PARA.
001600     DISPLAY "START"
001700     IF WS-DO-RECEIVE = "Y"
001800         MOVE "QUEUE1" TO IN-QUEUE
001900         RECEIVE CD-IN MESSAGE INTO WS-MSG
002000             NO DATA DISPLAY "NO MESSAGE"
002100         END-RECEIVE
002200         RECEIVE CD-IN SEGMENT INTO WS-MSG
002300             NO DATA DISPLAY "NO SEGMENT"
002400         END-RECEIVE
002500     END-IF
002600     DISPLAY "DONE"
002700     STOP RUN.
