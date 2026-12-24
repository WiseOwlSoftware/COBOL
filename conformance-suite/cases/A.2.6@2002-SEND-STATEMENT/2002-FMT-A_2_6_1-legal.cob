      *>--- conformance-case
      *> id: 2002-FMT-A_2_6_1-legal
      *> rules: [2002-FMT-A.2.6.1]
      *> accept: [2002]
      *> requires: [2002-B.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.1 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG      PIC 9 VALUE 0.
       01 WS-MSG       PIC X(10) VALUE "HELLO".
       01 WS-LINES     PIC 9 VALUE 2.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               SEND OUT-CD FROM WS-MSG
               SEND OUT-CD FROM WS-MSG WITH EMI
                   AFTER ADVANCING 2 LINES
               SEND OUT-CD WITH EGI
                   BEFORE ADVANCING WS-LINES LINES
               SEND OUT-CD FROM WS-MSG WITH ESI
                   AFTER ADVANCING PAGE REPLACING LINE
           END-IF
           DISPLAY "SEND FORMS ACCEPTED"
           STOP RUN.
