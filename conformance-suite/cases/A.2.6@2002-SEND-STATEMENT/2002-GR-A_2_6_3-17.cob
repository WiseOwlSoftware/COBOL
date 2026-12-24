      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-17
      *> rules: [2002-GR-A.2.6.3-17]
      *> accept: [2002]
      *> requires: [2002-B.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR17 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR17: 'When a receiving communication device does
      *> not support the replacement of characters ... appear
      *> superimposed'; DISPLAY cannot observe a device, and OUT-LEN is
      *> unedited numeric; what the text leaves to the implementor,
      *> which this test does not show: GR17 hinges on 'when a receiving
      *> communication device does not support the replacement of
      *> characters', a device capability. The SEND facility of Annex A
      *> is optional. No DISPLAY can show superimposition, so only
      *> acceptance of the form is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDREPL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-TEXT     PIC X(10) VALUE "HELLO-LINE".
       01  DO-SEND      PIC X     VALUE "N".
       01  LEN-ED       PIC Z9.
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
           MOVE 10 TO OUT-LEN
           MOVE "TERM1" TO OUT-DEST
           IF DO-SEND = "Y"
               SEND OUT-CD FROM MSG-TEXT WITH EMI
                   AFTER ADVANCING 1 LINE REPLACING LINE
               SEND OUT-CD FROM MSG-TEXT WITH EMI
                   AFTER ADVANCING 0 LINES
           END-IF
           MOVE OUT-LEN TO LEN-ED
           DISPLAY "LEN=" LEN-ED
           DISPLAY "TEXT=" MSG-TEXT(1:OUT-LEN)
           STOP RUN.
