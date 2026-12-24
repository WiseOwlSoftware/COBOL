      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-8-2
      *> rules: [2002-GR-A.2.6.3-8]
      *> accept: [2002]
      *> files: [mcs.json]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR8 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
