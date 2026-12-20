      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-1
      *> rules: [2002-GR-A.2.5.3-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR1 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which queue structures does the MCS define, and what
      *> must a RECEIVE naming queue 'ORDERS' do (message, NO DATA,
      *> status key) in a test run with no MCS configured? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG    PIC X VALUE 'N'.
       01  WS-BUF     PIC X(80).
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SUB-QUEUE-1 IS IN-SQ1
           SYMBOLIC SUB-QUEUE-2 IS IN-SQ2
           SYMBOLIC SUB-QUEUE-3 IS IN-SQ3
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-EKEY
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 'ORDERS' TO IN-Q
           MOVE 'EAST' TO IN-SQ1
           MOVE 'RUSH' TO IN-SQ2
           MOVE SPACES TO IN-SQ3
           IF WS-FLAG = 'Y'
               RECEIVE CD-IN MESSAGE INTO WS-BUF
                   NO DATA DISPLAY 'NO DATA'
               END-RECEIVE
           END-IF
           DISPLAY 'Q=' IN-Q '|'
           DISPLAY 'SQ1=' IN-SQ1 '|'
           DISPLAY 'SQ2=' IN-SQ2 '|'
           DISPLAY 'SQ3=' IN-SQ3 '|'
           STOP RUN.
