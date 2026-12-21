      *>--- conformance-case
      *> id: 2002-SR-A_2_5_2-1
      *> rules: [2002-SR-A.2.5.2-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.2 SR1 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVCD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG-AREA       PIC X(80).
       01 DO-RECEIVE     PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE COUNT IS IN-COUNT
           TEXT LENGTH IS IN-LEN
           STATUS KEY IS IN-STATUS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUE1" TO IN-QUEUE
           DISPLAY IN-QUEUE (1:6)
           IF DO-RECEIVE = "Y"
               PERFORM RECV-PARA
           END-IF
           DISPLAY "RECEIVE NOT EXECUTED"
           STOP RUN.
       RECV-PARA.
           RECEIVE CD-IN MESSAGE INTO MSG-AREA
               NO DATA
                   DISPLAY "NO DATA"
           END-RECEIVE.
