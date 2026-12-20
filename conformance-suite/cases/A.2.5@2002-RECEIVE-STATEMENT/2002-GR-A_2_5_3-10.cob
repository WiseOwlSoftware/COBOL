      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-10
      *> rules: [2002-GR-A.2.5.3-10]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR10 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Without an MCS queue that already holds a message, how
      *> can a standalone 2002 program observably show that only later
      *> RECEIVEs in the run unit return the rest of a partly received
      *> message? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG  PIC X(80).
       01 WS-REST PIC X(80).
       01 WS-FLAG PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-IN-REC.
          02 IN-QUEUE   PIC X(12).
          02 IN-SUB1    PIC X(12).
          02 IN-SUB2    PIC X(12).
          02 IN-SUB3    PIC X(12).
          02 IN-DATE    PIC 9(6).
          02 IN-TIME    PIC 9(8).
          02 IN-SOURCE  PIC X(12).
          02 IN-LEN     PIC 9(4).
          02 IN-ENDKEY  PIC X.
          02 IN-STATUS  PIC XX.
          02 IN-COUNT   PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
              MOVE "QUEUE1" TO IN-QUEUE
              RECEIVE CD-IN SEGMENT INTO WS-MSG
                 NO DATA DISPLAY "NO DATA 1"
              END-RECEIVE
              RECEIVE CD-IN MESSAGE INTO WS-REST
                 NO DATA DISPLAY "NO DATA 2"
              END-RECEIVE
           END-IF
           DISPLAY "RECEIVE GUARDED"
           DISPLAY "DONE"
           STOP RUN.
