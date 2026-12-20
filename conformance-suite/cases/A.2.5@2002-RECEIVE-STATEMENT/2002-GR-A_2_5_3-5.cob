      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-5
      *> rules: [2002-GR-A.2.5.3-5]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR5 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR5c: "If one or more queues or subqueues are
      *> unknown to the MCS, the appropriate status key code is stored
      *> and control is then transferred as if data had been made
      *> available."; what the text leaves to the implementor, which
      *> this test does not show: GR5: "The conditions under which data
      *> is not made available are defined by the implementor." Whether
      *> NOSUCHQUEUE is unknown to the MCS depends on MCS configuration.
      *> The Annex A communication facility is optional (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.1-113); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-AREA         PIC X(80) VALUE SPACES.
       01  RUN-FLAG         PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-IN-REC.
           05  CD-QUEUE     PIC X(12).
           05  CD-SQ1       PIC X(12).
           05  CD-SQ2       PIC X(12).
           05  CD-SQ3       PIC X(12).
           05  CD-DATE      PIC 9(6).
           05  CD-TIME      PIC 9(8).
           05  CD-SOURCE    PIC X(12).
           05  CD-LEN       PIC 9(4).
           05  CD-END-KEY   PIC X.
           05  CD-STATUS    PIC XX.
           05  CD-COUNT     PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF RUN-FLAG = 1
               RECEIVE CD-IN MESSAGE INTO MSG-AREA
                   NO DATA
                       DISPLAY "NO DATA BRANCH"
                   WITH DATA
                       DISPLAY "WITH DATA BRANCH"
               END-RECEIVE
           END-IF
           DISPLAY "RECEIVE ACCEPTED"
           STOP RUN.
