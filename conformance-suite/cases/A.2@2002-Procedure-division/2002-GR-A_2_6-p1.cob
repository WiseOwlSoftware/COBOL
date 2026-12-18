      *>--- conformance-case
      *> id: 2002-GR-A_2_6-p1
      *> rules: [2002-GR-A.2.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6 p1 (Procedure division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any program-observable
      *> result of SEND (status key value, text in the queue), and does
      *> it still define the COMMUNICATION SECTION/CD used to code SEND?
      *> If not, no output witness exists. Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG    PIC X VALUE "N".
       01 WS-MSG     PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-COUNT
           TEXT LENGTH IS TEXT-LEN
           STATUS KEY IS STAT-KEY
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS DEST-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DEST-COUNT
           MOVE 5 TO TEXT-LEN
           MOVE "OUTQ" TO DEST-NAME (1)
           IF WS-FLAG = "Y"
               SEND OUT-CD FROM WS-MSG WITH EMI
           END-IF
           DISPLAY DEST-COUNT
           DISPLAY TEXT-LEN
           DISPLAY "SEND NOT EXECUTED"
           STOP RUN.
