      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-7
      *> rules: [2002-GR-A.2.6.3-7]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR7 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> the disposition of a portion of a message that is not
      *> terminated by an EMI or EGI or that has not been eliminated by
      *> ... PURGE ... is undefined; what the text leaves to the
      *> implementor, which this test does not show: GR7 leaves
      *> undefined the disposition of an unterminated message portion,
      *> and the MCS does not send it, so a DISPLAY cannot show it. The
      *> Annex A communication facility is optional. Only acceptance of
      *> the form can be shown (undefined: §2002:B.2 item 53); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RUN-MCS         PIC 9 VALUE 0.
       01  MSG-AREA        PIC X(20) VALUE "PARTIAL MESSAGE".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-COUNT
           TEXT LENGTH IS TEXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS DEST-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF RUN-MCS = 1
               PERFORM SEND-PARA
           END-IF
           DISPLAY "SEND WITH ESI THEN PURGE ACCEPTED"
           STOP RUN.
       SEND-PARA.
           MOVE 1 TO DEST-COUNT
           MOVE "DEST1" TO DEST-NAME
           MOVE 15 TO TEXT-LEN
           SEND OUT-CD FROM MSG-AREA WITH ESI
           PURGE OUT-CD.
