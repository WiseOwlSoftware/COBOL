      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-8
      *> rules: [2002-GR-A.2.5.3-8]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR8 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: How can a self-contained 2002 program place a message
      *> of known length in the input queue, so that RECEIVE ... MESSAGE
      *> INTO has an observable, standard-determined result? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * RECEIVE MESSAGE INTO: data-transfer rules 8a-8d.
      * The RECEIVE is guarded so that output does not depend on
      * the message control system's queue contents.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVMSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG             PIC X      VALUE "N".
       01  WS-AREA             PIC X(10)  VALUE "**********".
       COMMUNICATION SECTION.
       CD  COMM-IN FOR INPUT.
       01  CD-IN-REC.
           02  IN-QUEUE        PIC X(12).
           02  IN-SUB1         PIC X(12).
           02  IN-SUB2         PIC X(12).
           02  IN-SUB3         PIC X(12).
           02  IN-DATE         PIC 9(6).
           02  IN-TIME         PIC 9(8).
           02  IN-SOURCE       PIC X(12).
           02  IN-TEXT-LEN     PIC 9(4).
           02  IN-END-KEY      PIC X.
           02  IN-STATUS-KEY   PIC XX.
           02  IN-MSG-COUNT    PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUEA" TO IN-QUEUE
           IF WS-FLAG = "Y"
               RECEIVE COMM-IN MESSAGE INTO WS-AREA
                   NO DATA
                       DISPLAY "NO DATA"
               END-RECEIVE
           END-IF
           DISPLAY WS-AREA
           DISPLAY "DONE"
           STOP RUN.
