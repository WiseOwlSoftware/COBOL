      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-3-legal
      *> rules: [2002-SR-A.2.6.2-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR3: "Identifier-2 shall reference a
      *> one-character integer without an operational sign." The legal
      *> side: SEND WITH an item described PIC 9 is accepted. The
      *> statement is not executed, since a destination is the
      *> implementor's to define. A compiler that refuses it fails. The
      *> test 2002-SR-A_2_6_2-3 holds the refusal of an item with an
      *> operational sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDSR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG       PIC X(10) VALUE "HELLO".
       01 END-IND   PIC 9 VALUE 3.
       01 GO-FLAG   PIC 9 VALUE 0.
       01 IND-ED    PIC Z.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE END-IND TO IND-ED
           DISPLAY "IND=" IND-ED
           IF GO-FLAG = 1
               MOVE 10 TO OUT-LEN
               SEND OUT-CD FROM MSG WITH END-IND
           END-IF
           MOVE 1 TO END-IND
           MOVE END-IND TO IND-ED
           DISPLAY "IND=" IND-ED
           STOP RUN.
