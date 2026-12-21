      *>--- conformance-case
      *> id: 2002-SR-A_2_2_2-3-legal
      *> rules: [2002-SR-A.2.2.2-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.2.2 SR3 (DISABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE 'N'.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-DCOUNT
           TEXT LENGTH IS OUT-TLEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 'Y'
               DISABLE OUTPUT OUT-CD
               DISPLAY 'DISABLED'
           ELSE
               DISPLAY 'DISABLE OUTPUT NOT EXECUTED'
           END-IF
           DISPLAY 'FLAG=' WS-FLAG
           STOP RUN.
