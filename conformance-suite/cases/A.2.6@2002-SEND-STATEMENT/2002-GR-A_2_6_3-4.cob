      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-4
      *> rules: [2002-GR-A.2.6.3-4]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR4 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-COUNT
           TEXT LENGTH IS TXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DEST-COUNT
           MOVE 5 TO TXT-LEN
           MOVE "TERM1" TO SYM-DEST
           MOVE "XX" TO STAT-KEY
           SEND OUT-CD FROM WS-MSG WITH EMI
           IF STAT-KEY = "XX"
               DISPLAY "NOT UPDATED"
           ELSE
               DISPLAY "UPDATED"
           END-IF
           STOP RUN.
