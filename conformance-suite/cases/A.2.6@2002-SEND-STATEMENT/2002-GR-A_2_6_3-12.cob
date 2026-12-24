      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-12
      *> rules: [2002-GR-A.2.6.3-12]
      *> accept: [2002]
      *> requires: [2002-B.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR12 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDADV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-DC
           TEXT LENGTH IS OUT-TL
           STATUS KEY IS OUT-SK
           ERROR KEY IS OUT-EK
           SYMBOLIC DESTINATION IS OUT-SD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-DC
           MOVE 5 TO OUT-TL
           MOVE "TERM1" TO OUT-SD
           SEND OUT-CD FROM MSG WITH EMI
               AFTER ADVANCING 2 LINES
           DISPLAY "DONE"
           STOP RUN.
