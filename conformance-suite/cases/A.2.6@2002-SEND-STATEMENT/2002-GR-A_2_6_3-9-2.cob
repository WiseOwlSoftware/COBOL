      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-9-2
      *> rules: [2002-GR-A.2.6.3-9]
      *> accept: [2002]
      *> files: [mcs.json]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR9 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDGR9D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W12 PIC X(12).
       01 T-A PIC X(5) VALUE "HELLO".
       01 T-B PIC X(5) VALUE "ABCDE".
       01 W-IND PIC 9.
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
           SYMBOLIC SUB-QUEUE-1 IS Q-S1
           SYMBOLIC SUB-QUEUE-2 IS Q-S2
           SYMBOLIC SUB-QUEUE-3 IS Q-S3
           SYMBOLIC SOURCE IS SRC
           TEXT LENGTH IS TL
           END KEY IS EK
           STATUS KEY IS SK
           MESSAGE COUNT IS MC.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACES TO Q-S1 Q-S2 Q-S3.
           MOVE "HOLD" TO Q.
           MOVE 1 TO DC.
           MOVE "LOOP" TO OD (1).
           MOVE 5 TO OL.
           MOVE 7 TO W-IND.
           SEND COUT FROM T-A WITH W-IND.
           DISPLAY "IND7 " OK.
           ACCEPT CIN COUNT.
           DISPLAY "COUNT " MC.
           MOVE 7 TO W-IND.
           SEND COUT WITH W-IND.
           DISPLAY "NOFROM7 " OK.
           MOVE 2 TO W-IND.
           MOVE 3 TO OL.
           SEND COUT FROM T-B WITH W-IND.
           DISPLAY "IND2 " OK.
           ACCEPT CIN COUNT.
           DISPLAY "COUNT " MC.
           MOVE SPACES TO W12.
           RECEIVE CIN MESSAGE INTO W12.
           DISPLAY "[" W12 "] " TL.
           MOVE 2 TO W-IND.
           SEND COUT FROM T-A WITH W-IND.
           MOVE 1 TO W-IND.
           SEND COUT FROM T-B WITH W-IND.
           MOVE 2 TO W-IND.
           SEND COUT WITH W-IND.
           DISPLAY "LONE2 " OK.
           ACCEPT CIN COUNT.
           DISPLAY "COUNT " MC.
           STOP RUN.
