      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-15
      *> rules: [2002-GR-A.2.6.3-15]
      *> accept: [2002]
      *> requires: [2002-B.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR15 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR15: 'If the ADVANCING phrase is ... specified
      *> and vertical positioning is applicable' characters are
      *> repositioned on the communication device; nothing reaches
      *> DISPLAY; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 22: SEND ADVANCING 'is dependent
      *> upon a device capable of vertical positioning'; the Annex A
      *> communication facility is optional. The test also DISPLAYs an
      *> unedited signed numeric item, whose form is the implementor's
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-22); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDADV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ADV-LINES      PIC S9(4) VALUE ZERO.
       01 ADV-ED         PIC -(4)9.
       01 RUN-SEND       PIC X VALUE "N".
       01 MSG            PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO ADV-LINES
           MOVE 5 TO OUT-LEN
           MOVE "TERM1" TO OUT-DEST
           IF RUN-SEND = "Y"
               SEND OUT-CD FROM MSG WITH EMI
                   AFTER ADVANCING ADV-LINES LINES
               SEND OUT-CD FROM MSG WITH EMI
                   BEFORE ADVANCING 1 LINE
               SEND OUT-CD FROM MSG WITH EMI
                   BEFORE ADVANCING PAGE
           END-IF
           MOVE ADV-LINES TO ADV-ED
           DISPLAY "ADV " ADV-ED
           DISPLAY "DONE"
           STOP RUN.
