      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-14
      *> rules: [2002-GR-A.2.6.3-14]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR14 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR14: on a device where vertical positioning is
      *> applicable and ADVANCING is not specified, act as if AFTER
      *> ADVANCING 1 LINE; what the text leaves to the implementor,
      *> which this test does not show: The communication facility of
      *> Annex A may be omitted. GR14 applies only 'on a device where
      *> vertical positioning is applicable', so whether and how lines
      *> advance depends on the device. DISPLAY of numeric OC-TEXT-LEN
      *> has an implementor-defined form (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-22); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDADV.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG       PIC X VALUE 'N'.
       01  WS-MSG        PIC X(10) VALUE 'HELLO LINE'.
       01  WS-LEN-ED     PIC Z(3)9.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-CD-REC.
           05  OC-DEST-COUNT  PIC 9(4).
           05  OC-TEXT-LEN    PIC 9(4).
           05  OC-STATUS      PIC XX.
           05  OC-ERR-KEY     PIC X.
           05  OC-SYM-DEST    PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OC-DEST-COUNT
           MOVE 10 TO OC-TEXT-LEN
           MOVE 'TERM1' TO OC-SYM-DEST
           IF WS-FLAG = 'Y'
               SEND OUT-CD FROM WS-MSG WITH EMI
           END-IF
           DISPLAY 'SEND WITHOUT ADVANCING ACCEPTED'
           MOVE OC-TEXT-LEN TO WS-LEN-ED
           DISPLAY WS-LEN-ED
           STOP RUN.
