      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-8
      *> rules: [2002-GR-A.2.6.3-8]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR8 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR8: only subsequent SEND statements in the same run unit shall
      *> cause the remaining portion of the message to be released — an
      *> MCS action no DISPLAY can witness; what the text leaves to the
      *> implementor, which this test does not show: The communication
      *> facility of Annex A is an optional element an implementation
      *> may omit, and message release and transmission are done by the
      *> MCS outside the program. Only acceptance of the ESI/EMI SEND
      *> form is portable; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDGR8.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG      PIC 9 VALUE 0.
       01  MSG-PART-1   PIC X(5) VALUE "HELLO".
       01  MSG-PART-2   PIC X(5) VALUE "WORLD".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-COUNT
           TEXT LENGTH IS TEXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               PERFORM SEND-PARA
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       SEND-PARA.
           MOVE 1 TO DEST-COUNT
           MOVE 5 TO TEXT-LEN
           MOVE "DEST1" TO SYM-DEST
           SEND OUT-CD FROM MSG-PART-1 WITH ESI
           SEND OUT-CD FROM MSG-PART-2 WITH EMI.
