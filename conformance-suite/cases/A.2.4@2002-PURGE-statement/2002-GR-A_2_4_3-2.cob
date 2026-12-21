      *>--- conformance-case
      *> id: 2002-GR-A_2_4_3-2
      *> rules: [2002-GR-A.2.4.3-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.4.3 GR2 (PURGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any observable result in the
      *> program (status key, received data, output) showing that a
      *> message sent WITH EMI/EGI survives a later PURGE, or is the
      *> effect visible only to the MCS? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PURGEEMI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RUN        PIC X VALUE "N".
       01  WS-MSG        PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-RUN = "Y"
               MOVE 1 TO OUT-COUNT
               MOVE 10 TO OUT-LEN
               MOVE "TERM1" TO OUT-DEST
               SEND OUT-CD FROM WS-MSG WITH EMI
               PURGE OUT-CD
           END-IF
           DISPLAY "PURGE AFTER EMI COMPILED"
           STOP RUN.
