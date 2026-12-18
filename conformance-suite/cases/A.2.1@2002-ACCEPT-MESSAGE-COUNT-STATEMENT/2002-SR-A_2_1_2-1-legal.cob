      *>--- conformance-case
      *> id: 2002-SR-A_2_1_2-1-legal
      *> rules: [2002-SR-A.2.1.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.1.2 SR1 (ACCEPT MESSAGE COUNT statement). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           MOVE 0 TO IN-COUNT
           IF WS-FLAG = 1
               ACCEPT CD-IN MESSAGE COUNT
               DISPLAY "NOT REACHED"
           END-IF
           DISPLAY "QUEUE " IN-QUEUE(1:6)
           DISPLAY "COUNT " IN-COUNT
           DISPLAY "INPUT CD ACCEPTED"
           STOP RUN.
