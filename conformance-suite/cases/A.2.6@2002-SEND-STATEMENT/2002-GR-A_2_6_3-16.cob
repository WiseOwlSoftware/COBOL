      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-16
      *> rules: [2002-GR-A.2.6.3-16]
      *> accept: [2002]
      *> requires: [2002-B.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR16 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text give any outcome a program can
      *> observe for REPLACING versus superimposition on the device,
      *> given the device and MCS behaviour lie outside the program?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDREPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG    PIC X VALUE "N".
       01  WS-LINE    PIC X(10) VALUE "ABCDEFGHIJ".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-COUNT
           TEXT LENGTH IS TEXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               MOVE 1 TO DEST-COUNT
               MOVE 10 TO TEXT-LEN
               MOVE "TERM1" TO SYM-DEST
               SEND OUT-CD FROM WS-LINE WITH EMI
                   BEFORE ADVANCING 1 LINE REPLACING LINE
               SEND OUT-CD FROM WS-LINE WITH EMI
                   BEFORE ADVANCING 1 LINE
           END-IF
           DISPLAY "SEND REPLACING LINE ACCEPTED"
           STOP RUN.
