      *>--- conformance-case
      *> id: 2002-SR-A_2_1_2-1-legal
      *> rules: [2002-SR-A.2.1.2-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.1.2 SR1: "Cd-name-1 shall reference an input CD."
      *> The legal side: ACCEPT MESSAGE COUNT of an input CD is
      *> accepted. The statement is not executed, since a queue is the
      *> implementor's to define. A compiler that refuses it fails. The
      *> test 2002-SR-A_2_1_2-1 holds the refusal of an output CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACMSGCNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-IN-AREA.
          05 IN-QUEUE    PIC X(12).
          05 IN-SUB1     PIC X(12).
          05 IN-SUB2     PIC X(12).
          05 IN-SUB3     PIC X(12).
          05 IN-DATE     PIC 9(6).
          05 IN-TIME     PIC 9(8).
          05 IN-SOURCE   PIC X(12).
          05 IN-TEXT-LEN PIC 9(4).
          05 IN-END-KEY  PIC X.
          05 IN-STATUS   PIC XX.
          05 IN-COUNT    PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUEA" TO IN-QUEUE
           IF WS-FLAG = 1
               ACCEPT CD-IN MESSAGE COUNT
               DISPLAY "NOT REACHED"
           END-IF
           DISPLAY "QUEUE " IN-QUEUE(1:6)
           DISPLAY "INPUT CD ACCEPTED"
           STOP RUN.
