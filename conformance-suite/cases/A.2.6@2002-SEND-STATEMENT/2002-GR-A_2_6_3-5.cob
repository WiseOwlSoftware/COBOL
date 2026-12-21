      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-5
      *> rules: [2002-GR-A.2.6.3-5]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR5 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> A.2.6.3 GR5: "The effect of having special control characters
      *> within the content of the data item referenced by identifier-1
      *> is undefined."; what the text leaves to the implementor, which
      *> this test does not show: GR5 leaves the effect of control
      *> characters in identifier-1 undefined, so no output can show it.
      *> The whole communication facility of Annex A is optional. Only
      *> acceptance of a SEND without control characters is portable
      *> (undefined: §2002:B.2 item 52); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDGR5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE "HELLO".
       01 DO-SEND PIC X VALUE "N".
       01 TL-ED PIC -(4)9.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DC
           MOVE 5 TO TL
           MOVE "TERM1" TO SYM-DEST
           IF DO-SEND = "Y"
               SEND OUT-CD FROM MSG WITH EMI
           END-IF
           MOVE TL TO TL-ED
           DISPLAY MSG
           DISPLAY TL-ED
           STOP RUN.
