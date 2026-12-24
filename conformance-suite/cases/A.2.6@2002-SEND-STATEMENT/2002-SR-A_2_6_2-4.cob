      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-4
      *> rules: [2002-SR-A.2.6.2-4]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR4: "Identifier-3 shall reference an integer
      *> data item." The legal side: SEND AFTER ADVANCING an item
      *> described PIC 9(2) is accepted. The statement is not executed,
      *> since a destination is the implementor's to define. A compiler
      *> that refuses it fails. The test 2002-SR-A_2_6_2-4-2 holds the
      *> refusal of an item that is not an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEND-FLAG    PIC 9 VALUE 0.
       01 MSG-TEXT     PIC X(10) VALUE "HELLO".
       01 LINE-CT      PIC 9(2) VALUE 2.
       01 LINE-ED      PIC Z9.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SEND-FLAG = 1
               SEND OUT-CD FROM MSG-TEXT WITH EMI
                   AFTER ADVANCING LINE-CT LINES
           END-IF
           MOVE LINE-CT TO LINE-ED
           DISPLAY LINE-ED
           DISPLAY "DONE"
           STOP RUN.
