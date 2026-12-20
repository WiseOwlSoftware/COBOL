      *>--- conformance-case
      *> id: 2002-SR-A_2_4_2-1
      *> rules: [2002-SR-A.2.4.2-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.4.2 SR1 (PURGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PURGEOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X(5) VALUE "START".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-DCOUNT
           TEXT LENGTH IS OUT-TLEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERRKEY
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-FLAG
           MOVE 1 TO OUT-DCOUNT
           MOVE "TERM1" TO OUT-DEST
           PURGE OUT-CD
           MOVE "AFTER" TO WS-FLAG
           DISPLAY WS-FLAG
           STOP RUN.
