      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-11
      *> rules: [2002-GR-A.2.6.3-11]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR11 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDEGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-AREA       PIC X(10) VALUE "HELLO".
       01  DO-SEND        PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-COUNT
           TEXT LENGTH IS TEXT-LEN
           STATUS KEY IS STAT-KEY
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF DO-SEND = "Y"
               MOVE 1 TO DEST-COUNT
               MOVE 5 TO TEXT-LEN
               SEND OUT-CD FROM MSG-AREA WITH EMI
               SEND OUT-CD FROM MSG-AREA WITH EGI
           END-IF
           DISPLAY "EMI WITHOUT ESI ACCEPTED"
           DISPLAY "EGI WITHOUT ESI OR EMI ACCEPTED"
           STOP RUN.
