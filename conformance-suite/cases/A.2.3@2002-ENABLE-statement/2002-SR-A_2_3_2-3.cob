      *>--- conformance-case
      *> id: 2002-SR-A_2_3_2-3
      *> rules: [2002-SR-A.2.3.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3.2 SR3 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENBOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG             PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-COUNT
           MOVE 5 TO OUT-LEN
           MOVE "TERM01" TO OUT-DEST
           IF WS-FLAG = "Y"
               PERFORM ENABLE-PARA
           END-IF
           DISPLAY OUT-COUNT
           DISPLAY OUT-LEN
           DISPLAY "ENABLE OUTPUT ACCEPTED"
           STOP RUN.
       ENABLE-PARA.
           ENABLE OUTPUT OUT-CD WITH KEY "SECRET".
