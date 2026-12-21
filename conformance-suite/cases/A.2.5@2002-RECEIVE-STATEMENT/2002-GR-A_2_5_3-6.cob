      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-6
      *> rules: [2002-GR-A.2.5.3-6]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR6 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR6: CD data items are 'appropriately updated by
      *> the MCS'; status 20 needs the queue to be unknown to the MCS,
      *> and which names the MCS knows is not fixed by the 2002 text;
      *> what the text leaves to the implementor, which this test does
      *> not show: Annex A communication facility is optional. GR5: 'The
      *> conditions under which data is not made available are defined
      *> by the implementor'. Whether QZ9NOSUCHQ is a queue known to the
      *> MCS is left to the implementation and installation (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-113); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(80) VALUE SPACES.
       01 WS-FLAG PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           TEXT LENGTH IS IN-LEN
           STATUS KEY IS IN-STATUS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               RECEIVE CD-IN MESSAGE INTO WS-MSG
                   NO DATA CONTINUE
               END-RECEIVE
           END-IF
           DISPLAY "RECEIVE ACCEPTED"
           STOP RUN.
