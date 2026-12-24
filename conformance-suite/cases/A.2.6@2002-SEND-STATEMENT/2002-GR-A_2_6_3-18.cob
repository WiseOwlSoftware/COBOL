      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-18
      *> rules: [2002-GR-A.2.6.3-18]
      *> accept: [2002]
      *> requires: [2002-B.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR18 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDGR18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG       PIC X(5) VALUE "HELLO".
       01 DO-SEND   PIC X VALUE "N".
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
           MOVE 1 TO OUT-COUNT
           MOVE 5 TO OUT-LEN
           MOVE "TERM1" TO OUT-DEST (1)
           IF DO-SEND = "Y"
               SEND OUT-CD FROM MSG WITH EMI
                   AFTER ADVANCING 1 LINE
               SEND OUT-CD FROM MSG WITH EMI
                   BEFORE ADVANCING 1 LINE REPLACING LINE
           END-IF
           DISPLAY "MSG=" MSG
           DISPLAY "DONE"
           STOP RUN.
