      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-6
      *> rules: [2002-SR-A.2.6.2-6]
      *> accept: [2002]
      *> requires: [2002-B.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR6 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(5) VALUE "HELLO".
       01 WS-SW PIC 9 VALUE 0.
       01 WS-ADV PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-DC
           TEXT LENGTH IS OUT-TL
           STATUS KEY IS OUT-SK
           SYMBOLIC DESTINATION IS OUT-SD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-SW = 1
               SEND OUT-CD FROM WS-MSG WITH EMI
                   AFTER ADVANCING 0 LINES
               SEND OUT-CD FROM WS-MSG WITH EMI
                   BEFORE ADVANCING WS-ADV LINES
           END-IF
           DISPLAY "OK"
           STOP RUN.
