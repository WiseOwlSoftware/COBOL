      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-4-2
      *> rules: [2002-SR-A.2.6.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.2 SR4 (SEND statement). A refusal: the rule forbids
      *> line 19 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL6171 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG   PIC X(10) VALUE "HELLO".
       01 ADV   PIC 9V9 VALUE 1.0.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-COUNT
           MOVE 5 TO OUT-LEN
           MOVE "TERM1" TO OUT-DEST
           SEND OUT-CD FROM MSG WITH EMI
               AFTER ADVANCING ADV LINES
           STOP RUN.
