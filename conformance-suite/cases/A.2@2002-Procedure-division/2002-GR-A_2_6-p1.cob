      *>--- conformance-case
      *> id: 2002-GR-A_2_6-p1
      *> rules: [2002-GR-A.2.6-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6 p1 (Procedure division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SEND releases a message to output queues
      *> maintained by the MCS; the test never executes SEND, and it
      *> DISPLAYs unedited numeric items DEST-COUNT and TEXT-LEN; what
      *> the text leaves to the implementor, which this test does not
      *> show: The SEND statement belongs to the communication facility
      *> of Annex A, which an implementation may omit. The effect of the
      *> MCS queues is not visible through DISPLAY. Only that the form
      *> is accepted can be shown portably; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG    PIC X VALUE "N".
       01 WS-MSG     PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-COUNT
           TEXT LENGTH IS TEXT-LEN
           STATUS KEY IS STAT-KEY
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS DEST-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DEST-COUNT
           MOVE 5 TO TEXT-LEN
           MOVE "OUTQ" TO DEST-NAME (1)
           IF WS-FLAG = "Y"
               SEND OUT-CD FROM WS-MSG WITH EMI
           END-IF
           DISPLAY "SEND NOT EXECUTED"
           STOP RUN.
