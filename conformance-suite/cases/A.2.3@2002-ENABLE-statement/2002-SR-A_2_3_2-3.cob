      *>--- conformance-case
      *> id: 2002-SR-A_2_3_2-3
      *> rules: [2002-SR-A.2.3.2-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.2 SR3 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> A.2.3.1 format is ENABLE {INPUT [TERMINAL] | I-O TERMINAL |
      *> OUTPUT} cd-name-1; no WITH KEY phrase. Numeric OUT-COUNT and
      *> OUT-LEN are DISPLAYed; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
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
           MOVE "TERM01" TO OUT-DEST
           IF WS-FLAG = "Y"
               PERFORM ENABLE-PARA
           END-IF
           DISPLAY "ENABLE OUTPUT ACCEPTED"
           STOP RUN.
       ENABLE-PARA.
           ENABLE OUTPUT OUT-CD.
