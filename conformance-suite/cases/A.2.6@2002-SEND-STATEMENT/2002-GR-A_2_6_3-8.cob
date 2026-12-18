      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-8
      *> rules: [2002-GR-A.2.6.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR8 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What output, if any, must a program show to reveal that the
      *> remainder of a partially sent message is released only by later
      *> SENDs in the same run unit, given MCS behaviour is outside the
      *> program? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDGR8.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG      PIC X VALUE "N".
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
           MOVE 1 TO DEST-COUNT
           MOVE 5 TO TEXT-LEN
           DISPLAY "DEST COUNT " DEST-COUNT
           DISPLAY "TEXT LENGTH " TEXT-LEN
           IF WS-FLAG = "Y"
               PERFORM SEND-PARA
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       SEND-PARA.
           MOVE "DEST1" TO SYM-DEST
           SEND OUT-CD FROM MSG-PART-1 WITH ESI
           SEND OUT-CD FROM MSG-PART-2 WITH EMI.
