      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-7
      *> rules: [2002-GR-A.2.6.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR7 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What outcome visible inside the run unit, if any, does the 2002
      *> text require for an unterminated message portion, given its
      *> disposition is undefined and only MCS non-delivery is stated?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RUN-MCS         PIC X VALUE "N".
       01  MSG-AREA        PIC X(20) VALUE "PARTIAL MESSAGE".
       01  SEG-COUNT       PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-COUNT
           TEXT LENGTH IS TEXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS DEST-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF RUN-MCS = "Y"
               PERFORM SEND-PARA
           END-IF
           DISPLAY "MESSAGE AREA: " MSG-AREA
           DISPLAY "SEGMENTS SENT: " SEG-COUNT
           STOP RUN.
       SEND-PARA.
           MOVE 1 TO DEST-COUNT
           MOVE "DEST1" TO DEST-NAME
           MOVE 15 TO TEXT-LEN
           SEND OUT-CD FROM MSG-AREA WITH ESI
           ADD 1 TO SEG-COUNT
           PURGE OUT-CD.
