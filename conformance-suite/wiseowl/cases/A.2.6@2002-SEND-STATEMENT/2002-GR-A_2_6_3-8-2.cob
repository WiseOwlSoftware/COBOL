      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-8-2
      *> rules: [2002-GR-A.2.6.3-8]
      *> accept: [2002]
      *> files: [mcs.json]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR8: "Once the execution of a SEND statement has
      *> released a portion of a message to the MCS, only subsequent
      *> execution of SEND statements in the same run unit shall cause
      *> the remaining portion of the message to be released." Which
      *> queues and destinations exist is the implementor's; WiseOwl
      *> COBOL's message control system reads them from mcs.json
      *> (docs/conformance/3.3/index.md), which stands beside this
      *> test: the destination LOOP feeds the queue HOLD. A portion is
      *> sent, and two counts of HOLD show no message. The next SEND of
      *> the run unit, with EMI, completes the message, which is
      *> counted once and received whole. The row is ruled
      *> implementor-only (conformance-suite/implementor-only.json);
      *> this test pins the choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDGR8D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W12 PIC X(12).
       01 T-A PIC X(5) VALUE "HELLO".
       01 T-B PIC X(5) VALUE "WORLD".
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS OL
           STATUS KEY IS OK
           DESTINATION TABLE OCCURS 3 TIMES
           ERROR KEY IS OE
           SYMBOLIC DESTINATION IS OD.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS Q
           SYMBOLIC SOURCE IS SRC
           TEXT LENGTH IS TL
           END KEY IS EK
           STATUS KEY IS SK
           MESSAGE COUNT IS MC.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "HOLD" TO Q.
           MOVE 1 TO DC.
           MOVE "LOOP" TO OD (1).
           MOVE 5 TO OL.
           SEND COUT FROM T-A.
           DISPLAY "PORTION " OK.
           ACCEPT CIN COUNT.
           DISPLAY "COUNT1 " MC.
           ACCEPT CIN COUNT.
           DISPLAY "COUNT2 " MC.
           SEND COUT FROM T-B WITH EMI.
           DISPLAY "EMI " OK.
           ACCEPT CIN COUNT.
           DISPLAY "COUNT3 " MC.
           MOVE SPACES TO W12.
           RECEIVE CIN MESSAGE INTO W12.
           DISPLAY "[" W12 "] " TL.
           STOP RUN.
