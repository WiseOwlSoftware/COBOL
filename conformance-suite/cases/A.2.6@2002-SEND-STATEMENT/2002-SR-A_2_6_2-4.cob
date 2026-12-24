      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-4
      *> rules: [2002-SR-A.2.6.2-4]
      *> accept: [2002]
      *> requires: [2002-B.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR4 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> SR4: "Identifier-3 shall reference an integer data item." Only
      *> acceptance of an integer identifier in ADVANCING is portable;
      *> the test also DISPLAYs unedited numeric LINE-CT; what the text
      *> leaves to the implementor, which this test does not show: The
      *> SEND statement belongs to the communication facility of Annex
      *> A, an optional element an implementation may omit. Whether SEND
      *> ... ADVANCING identifier-3 is accepted at all is the
      *> implementor's choice; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEND-FLAG    PIC 9 VALUE 0.
       01 MSG-TEXT     PIC X(10) VALUE "HELLO".
       01 LINE-CT      PIC 9(2) VALUE 2.
       01 LINE-ED      PIC Z9.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SEND-FLAG = 1
               SEND OUT-CD FROM MSG-TEXT WITH EMI
                   AFTER ADVANCING LINE-CT LINES
           END-IF
           MOVE LINE-CT TO LINE-ED
           DISPLAY LINE-ED
           DISPLAY "DONE"
           STOP RUN.
