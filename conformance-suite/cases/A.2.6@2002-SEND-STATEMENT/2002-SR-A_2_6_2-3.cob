      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-3
      *> rules: [2002-SR-A.2.6.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.2 SR3 (SEND statement). A refusal: the rule forbids
      *> line 15 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL6171 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG   PIC X(10) VALUE "HELLO".
       01  EKEY  PIC S9 VALUE 1.
       01  EKEY2 PIC 9 VALUE 1.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DCNT
           TEXT LENGTH IS TLEN
           STATUS KEY IS SKEY.
       PROCEDURE DIVISION.
           SEND OUT-CD FROM MSG WITH EKEY.
           STOP RUN.
