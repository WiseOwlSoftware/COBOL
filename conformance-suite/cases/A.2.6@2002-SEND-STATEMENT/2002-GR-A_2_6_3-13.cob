      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-13
      *> rules: [2002-GR-A.2.6.3-13]
      *> accept: [2002]
      *> requires: [2002-B.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR13 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR13: with identifier-2 zero, ADVANCING and
      *> REPLACING "are ignored by the MCS"; this acts only on a
      *> communication device and is never shown by DISPLAY; what the
      *> text leaves to the implementor, which this test does not show:
      *> The SEND statement belongs to the communication facility of
      *> Annex A, which an implementation may omit. Its effect
      *> (positioning on a device) rests with the MCS and the device
      *> (B.3 item 22), so only acceptance of the form is portable
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-22); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE "HELLO".
       01 END-IND PIC 9 VALUE 0.
       01 RUN-SEND PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
           IF RUN-SEND = 1
               MOVE 1 TO OUT-CNT
               MOVE 5 TO OUT-LEN
               MOVE "TERM1" TO OUT-DEST
               SEND OUT-CD FROM MSG WITH END-IND
                   AFTER ADVANCING 2 LINES
           END-IF
           DISPLAY "SEND WITH ZERO INDICATOR ACCEPTED"
           DISPLAY MSG
           STOP RUN.
