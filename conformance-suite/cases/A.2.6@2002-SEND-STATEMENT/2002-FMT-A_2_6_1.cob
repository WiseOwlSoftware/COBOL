      *>--- conformance-case
      *> id: 2002-FMT-A_2_6_1
      *> rules: [2002-FMT-A.2.6.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.1 (SEND statement). A refusal: the rule forbids
      *> line 17 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2269 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(10) VALUE "HELLO".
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
           SEND OUT-CD FROM MSG WITH EMI ADVANCING 1 LINE
           STOP RUN.
